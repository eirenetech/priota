import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/emojis_api.dart';
import 'package:priota/features/groups/group_emojis_screen.dart';

import 'helpers.dart';

Map<String, dynamic> emojiJson(int id, String shortcode) => {
  'id': id,
  'shortcode': shortcode,
  'url': '',
  'uploadId': 300 + id,
  'createdBy': userJson(2, 'Anna Andersen'),
  'createdAt': '2026-11-02T10:00:00.000Z',
  'can': {'delete': true},
};

void main() {
  setUp(setUpTestEnv);

  test('slugifyEmojiName and sanitizeShortcode', () {
    expect(slugifyEmojiName('Glad Kat.PNG'), 'glad_kat');
    expect(slugifyEmojiName('ææ.png'), 'emoji');
    expect(slugifyEmojiName('${'a' * 60}.gif').length, 50);
    expect(sanitizeShortcode('Hej Med:Dig'), 'hejmeddig');
  });

  group('EmojisApi', () {
    late List<http.Request> log;
    late ApiClient api;

    setUp(() {
      log = [];
      api = ApiClient(
        httpClient: fakeApi(log, (req, path) {
          if (path == '/groups/7/emojis' && req.method == 'GET') {
            return list([emojiJson(1, 'kat')]);
          }
          if (path == '/groups/7/emojis/kat' && req.method == 'GET') {
            return ok({
              'shortcode': 'kat',
              'available': false,
              'conflict': 'group',
            });
          }
          if (path == '/me/emojis') {
            return list([
              {'id': 9, 'shortcode': 'hund', 'url': ''},
            ]);
          }
          return null;
        }),
      )..token = 't';
    });

    test('list: limit 100, by group id', () async {
      final list = await api.fetchGroupEmojis(7);
      expect(list.single.shortcode, 'kat');
      expect(list.single.createdBy?.name, 'Anna Andersen');
      expect(log.single.url.queryParameters['limit'], '100');
    });

    test('availability', () async {
      final a = await api.checkEmojiShortcode(7, 'kat');
      expect(a.available, isFalse);
      expect(a.conflict, 'group');
    });

    test('create from an upload or from an own emoji', () async {
      await api.createGroupEmoji(7, 'kat', uploadId: 5);
      await api.createGroupEmoji(7, 'hund', fromEmojiId: 9);
      expect(log[0].method, 'POST');
      expect(apiPath(log[0]), '/groups/7/emojis');
      expect(jsonDecode(log[0].body), {'shortcode': 'kat', 'uploadId': 5});
      expect(jsonDecode(log[1].body), {'shortcode': 'hund', 'fromEmojiId': 9});
    });

    test('delete', () async {
      await api.deleteGroupEmoji(7, 'kat');
      expect(log.single.method, 'DELETE');
      expect(apiPath(log.single), '/groups/7/emojis/kat');
    });

    test('my emojis elsewhere', () async {
      final mine = await api.fetchMyEmojis(exceptGroup: 7);
      expect(mine.single.id, 9);
      expect(log.single.url.queryParameters['exceptGroup'], '7');
      expect(log.single.url.queryParameters['limit'], '100');
    });
  });

  group('emojis page', () {
    http.Response? handler(
      http.Request req,
      String path, {
      Map<String, dynamic>? group,
      List<Map<String, dynamic>>? emojis,
    }) {
      if (path == '/groups/naboer' && req.method == 'GET') {
        return ok(group ?? groupJson(status: 'active'));
      }
      if (path == '/groups/7/emojis' && req.method == 'GET') {
        return list(emojis ?? [emojiJson(1, 'kat')]);
      }
      if (path == '/me/emojis') {
        return list([
          {'id': 9, 'shortcode': 'hund', 'url': ''},
        ]);
      }
      if (path.startsWith('/groups/7/emojis/') && req.method == 'GET') {
        return ok({
          'shortcode': path.split('/').last,
          'available': true,
          'conflict': null,
        });
      }
      return null;
    }

    testWidgets('a member who may not add: the list, no form, no delete', (
      tester,
    ) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupEmojisScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => handler(r, p)),
      );
      await settle(tester);
      expect(find.text(':kat:'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
      expect(find.text('Tilføj'), findsNothing);
      expect(log.any((r) => apiPath(r) == '/me/emojis'), isFalse);
    });

    testWidgets('empty, for someone who may not add', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupEmojisScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => handler(r, p, emojis: const [])),
      );
      await settle(tester);
      expect(find.text('Ingen brugerdefinerede emojis endnu'), findsOneWidget);
    });

    testWidgets('switched off: says so, no form', (tester) async {
      final log = <http.Request>[];
      final g = groupJson(
        status: 'active',
        can: groupCan(administer: true, moderate: true),
      )..['customEmojisEnabled'] = false;
      await pumpScreen(
        tester,
        const GroupEmojisScreen(slug: 'naboer'),
        client: fakeApi(log, (r, p) => handler(r, p, group: g)),
      );
      await settle(tester);
      expect(
        find.text('Brugerdefinerede emojis er slået fra i denne gruppe'),
        findsOneWidget,
      );
      expect(find.text('Tilføj'), findsNothing);
    });

    testWidgets('admin: reuse an own emoji, add it; delete after confirm', (
      tester,
    ) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupEmojisScreen(slug: 'naboer'),
        client: fakeApi(
          log,
          (r, p) => handler(
            r,
            p,
            group: groupJson(
              status: 'active',
              role: 'admin',
              can: groupCan(administer: true, moderate: true),
            ),
          ),
        ),
      );
      await settle(tester);
      final mine = log.firstWhere((r) => apiPath(r) == '/me/emojis');
      expect(mine.url.queryParameters['exceptGroup'], '7');

      // Reuse :hund: from another group.
      await tester.tap(find.byTooltip(RegExp('hund')));
      await tester.pump(const Duration(milliseconds: 400));
      await settle(tester);
      expect(log.any((r) => apiPath(r) == '/groups/7/emojis/hund'), isTrue);
      await tester.tap(find.text('Tilføj'));
      await settle(tester);
      final create = log.firstWhere(
        (r) => r.method == 'POST' && apiPath(r) == '/groups/7/emojis',
      );
      expect(jsonDecode(create.body), {'shortcode': 'hund', 'fromEmojiId': 9});

      // Delete with the inline confirmation.
      await tester.tap(find.byIcon(Icons.delete_outline));
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Slet'));
      await settle(tester);
      expect(
        log.any(
          (r) => r.method == 'DELETE' && apiPath(r) == '/groups/7/emojis/kat',
        ),
        isTrue,
      );
      expect(find.text(':kat:'), findsNothing);
    });

    testWidgets('search shows from six emojis and filters', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupEmojisScreen(slug: 'naboer'),
        client: fakeApi(
          log,
          (r, p) => handler(
            r,
            p,
            emojis: [
              for (final (i, s) in [
                'kat',
                'hund',
                'ko',
                'gris',
                'hest',
                'and',
              ].indexed)
                emojiJson(i + 1, s),
            ],
          ),
        ),
      );
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'h');
      await tester.pump();
      expect(find.text(':hund:'), findsOneWidget);
      expect(find.text(':hest:'), findsOneWidget);
      expect(find.text(':kat:'), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.text('Ingen emojis matcher søgningen'), findsOneWidget);
    });
  });
}
