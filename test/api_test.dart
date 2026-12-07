import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/theta_api.dart';
import 'package:priota/core/config.dart';

import 'fixtures.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test(
    'sends bearer token, client header and query; parses a feed page',
    () async {
      late http.Request seen;
      final api = ApiClient(
        httpClient: MockClient((req) async {
          seen = req;
          return jsonResponse(
            envelope(
              [
                {'sortedAt': '2026-12-01T10:00:00.000Z', 'post': postJson(42)},
              ],
              page: {
                'nextCursor': 'abc',
                'prevCursor': null,
                'hasMore': true,
                'limit': 20,
              },
            ),
          );
        }),
      )..token = 'secret';

      final page = await api.feed(sort: 'popular');

      expect(
        seen.url.toString(),
        '$kThetaUrl/api/v1/feed?sort=popular&limit=20',
      );
      expect(seen.headers['Authorization'], 'Bearer secret');
      expect(seen.headers['X-Theta-Client'], kClientId);
      expect(seen.headers.containsKey('Origin'), isFalse);

      expect(page.items.single.id, 42);
      expect(page.items.single.title, 'Fællesspisning fredag');
      expect(page.items.single.group.slug, 'naboer');
      expect(page.items.single.reactions.counts.single.mine, isTrue);
      expect(page.nextCursor, 'abc');
      expect(page.hasMore, isTrue);
    },
  );

  test(
    'maps the error envelope to ApiException and reports a dead session',
    () async {
      var unauthorized = 0;
      final api =
          ApiClient(
              httpClient: MockClient(
                (_) async => jsonResponse({
                  'error': {
                    'code': 'unauthenticated',
                    'message': 'Log ind',
                    'fields': null,
                    'retryAfter': null,
                  },
                }, 401),
              ),
            )
            ..token = 'old'
            ..onUnauthorized = () => unauthorized++;

      await expectLater(
        api.get('/me'),
        throwsA(
          isA<ApiException>().having((e) => e.code, 'code', 'unauthenticated'),
        ),
      );
      expect(unauthorized, 1);
    },
  );

  test('a 401 on login (no token) does not count as a dead session', () async {
    var unauthorized = 0;
    final api = ApiClient(
      httpClient: MockClient(
        (_) async => jsonResponse({
          'error': {'code': 'invalidCredentials', 'message': 'Forkert'},
        }, 401),
      ),
    )..onUnauthorized = () => unauthorized++;

    await expectLater(
      api.post('/sessions', body: {'login': 'a', 'password': 'b'}),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'invalidCredentials'),
      ),
    );
    expect(unauthorized, 0);
  });

  test('network failure becomes code "network"', () async {
    final api = ApiClient(
      httpClient: MockClient(
        (_) async => throw http.ClientException('offline'),
      ),
    );
    await expectLater(
      api.get('/me'),
      throwsA(
        isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', isTrue),
      ),
    );
  });

  test(
    'reply goes to the comment id; reaction delete sends emoji in the query',
    () async {
      final seen = <http.Request>[];
      final api = ApiClient(
        httpClient: MockClient((req) async {
          seen.add(req);
          if (req.url.path.endsWith('/comments')) {
            return jsonResponse(
              envelope({
                'id': 99,
                'parentId': 5,
                'author': user(1, 'Mig'),
                'isAnonymous': false,
                'bodyHtml': '<p>Svar</p>',
                'bodyBlocks': null,
                'attachments': [],
                'createdAt': '2026-12-01T10:00:00.000Z',
                'reactions': {'counts': [], 'mine': null},
                'replyCount': 0,
                'isHidden': false,
                'can': {'reply': true, 'react': true},
                'state': 'comment',
                'depth': 1,
              }),
              201,
            );
          }
          return jsonResponse(
            envelope({
              'postId': 5,
              'reactions': {'counts': [], 'mine': null},
            }),
          );
        }),
      )..token = 't';

      final c = await api.addComment(5, 'Svar');
      expect(seen.last.method, 'POST');
      expect(seen.last.url.path, '/api/v1/posts/5/comments');
      expect(jsonDecode(seen.last.body), {'bodyMarkdown': 'Svar'});
      expect(c.depth, 1);

      final r = await api.toggleReaction(5, '👍', mine: true);
      expect(seen.last.method, 'DELETE');
      expect(seen.last.url.queryParameters['emoji'], '👍');
      expect(r.counts, isEmpty);
    },
  );

  test('conversation title falls back to the other participants', () {
    final c = Conversation.fromJson({
      'id': 1,
      'name': null,
      'avatar': avatar,
      'isGroup': true,
      'isSelfConversation': false,
      'group': null,
      'participants': [
        {'user': user(1, 'Mig'), 'isSelf': true},
        {'user': user(2, 'Anna'), 'isSelf': false},
        {'user': user(3, 'Bo'), 'isSelf': false},
      ],
      'state': 'accepted',
      'unreadCount': 2,
    });
    expect(c.title, 'Anna, Bo');
    expect(c.isUnread, isTrue);
  });
}
