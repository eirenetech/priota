import 'package:flutter_test/flutter_test.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/upload.dart';
import 'package:priota/features/posts/models.dart';
import 'package:priota/features/posts/posts_api.dart';

import 'posts_fixtures.dart';

void main() {
  test('fetchPost parses the extra fields', () async {
    final fake = FakeTheta({
      'GET /posts/42': (_) => jsonResponse(
        envelope(
          postJson(
            42,
            polls: [pollJson()],
            bodyMarkdown: 'Hej @[3]',
            appCard: {
              'externalId': 'x',
              'title': 'Kort',
              'subtitle': null,
              'badge': {'text': 'Ny', 'tone': 'info'},
              'fields': [
                {'label': 'A', 'value': 'B'},
              ],
              'body': null,
              'actions': [
                {
                  'id': 'ok',
                  'label': 'OK',
                  'style': 'primary',
                  'confirm': null,
                },
              ],
              'link': null,
              'app': {'name': 'App', 'logoUrl': null},
              'updatedAt': '2026-12-01T10:00:00.000Z',
            },
          ),
        ),
      ),
    });
    final p = await fake.api().fetchPost(42);
    expect(p.id, 42);
    expect(p.bodyMarkdown, 'Hej @[3]');
    expect(p.fullPolls.single.options.first.digest, 'a1');
    expect(p.appCard!.actions.single.id, 'ok');
    expect(p.appCard!.badgeText, 'Ny');
    expect(p.topLevelCommentCount, 1);
    expect(p.isPending, isFalse);
  });

  test('createPost sends the body with an Idempotency-Key', () async {
    final fake = FakeTheta({
      'POST /groups/naboer/posts': (_) =>
          jsonResponse(envelope(postJson(99)), 201),
    });
    final p = await fake.api().createPost(
      'naboer',
      bodyMarkdown: 'Hej @[3]',
      title: '  Titel ',
      attachments: [
        const AttachmentInput(11),
        const AttachmentInput(12, altText: 'En kat', altTextSet: true),
      ],
      polls: [
        const PollInput(name: 'Q', options: ['a', 'b'], multiple: true),
      ],
      isAnonymous: true,
      idempotencyKey: 'key-1',
    );
    expect(p.id, 99);
    final req = fake.calls('POST', '/groups/naboer/posts').single;
    expect(req.headers['Idempotency-Key'], 'key-1');
    final body = fake.lastBody('POST', '/groups/naboer/posts');
    expect(body['bodyMarkdown'], 'Hej @[3]');
    expect(body['title'], 'Titel');
    expect(body['isAnonymous'], true);
    expect(body['dismissedLinkPreviewUrl'], isNull);
    expect(body['attachments'], [
      {'uploadId': 11},
      {'uploadId': 12, 'altText': 'En kat'},
    ]);
    expect(body['polls'], [
      {
        'name': 'Q',
        'type': 'multiple',
        'votersVisible': true,
        'results': 'always',
        'closeAt': null,
        'options': ['a', 'b'],
      },
    ]);
  });

  test('updatePost patches only what is given', () async {
    final fake = FakeTheta({
      'PATCH /posts/42': (_) => jsonResponse(envelope(postJson(42))),
    });
    await fake.api().updatePost(
      42,
      bodyMarkdown: 'Ny',
      attachments: [const AttachmentInput(3)],
    );
    expect(fake.lastBody('PATCH', '/posts/42'), {
      'bodyMarkdown': 'Ny',
      'attachments': [
        {'uploadId': 3},
      ],
    });
  });

  test('delete, hide, unhide and the POST-only actions', () async {
    final fake = FakeTheta({
      'DELETE /posts/42': (_) => jsonResponse(null, 204),
      'POST /posts/42/hide': (_) =>
          jsonResponse(envelope({...postJson(42), 'isHidden': true})),
      'POST /posts/42/unhide': (_) => jsonResponse(envelope(postJson(42))),
      'POST /posts/42/pin': (_) =>
          jsonResponse(envelope({...postJson(42), 'isPinned': true})),
      'POST /posts/42/unpin': (_) => jsonResponse(envelope(postJson(42))),
      'POST /posts/42/make-public': (_) =>
          jsonResponse(envelope({...postJson(42), 'isPublic': true})),
      'POST /posts/42/make-private': (_) =>
          jsonResponse(envelope(postJson(42))),
      'POST /posts/42/share-in-chat': (_) =>
          jsonResponse(envelope(postJson(42))),
      'PUT /posts/42/mute': (_) => jsonResponse(null, 204),
      'DELETE /posts/42/mute': (_) => jsonResponse(null, 204),
    });
    final api = fake.api();
    await api.deletePost(42, ruleId: 3);
    expect(
      fake.calls('DELETE', '/posts/42').single.url.queryParameters['ruleId'],
      '3',
    );
    final hidden = await api.hidePost(42, ruleId: 4);
    expect(hidden['isHidden'], true);
    expect(fake.lastBody('POST', '/posts/42/hide'), {
      'reason': null,
      'ruleId': 4,
    });
    await api.unhidePost(42);
    expect(fake.lastBody('POST', '/posts/42/unhide'), {'reason': null});
    expect((await api.pinPost(42)).isPinned, isTrue);
    await api.unpinPost(42);
    expect((await api.makePostPublic(42)).raw['isPublic'], true);
    await api.makePostPrivate(42);
    await api.shareInChat(42);
    await api.mutePost(42);
    await api.unmutePost(42);
    expect(fake.calls('PUT', '/posts/42/mute'), hasLength(1));
    expect(fake.calls('DELETE', '/posts/42/mute'), hasLength(1));
  });

  test('flag and illegal report carry an Idempotency-Key', () async {
    final fake = FakeTheta({
      'POST /posts/42/flags': (_) => jsonResponse(envelope({'id': 1}), 201),
      'POST /posts/42/reports': (_) =>
          jsonResponse(envelope({'id': 1, 'status': 'open'}), 201),
    });
    final api = fake.api();
    await api.flagPost(42, reason: ' grimt ', ruleId: 2, idempotencyKey: 'k');
    expect(
      fake.calls('POST', '/posts/42/flags').single.headers['Idempotency-Key'],
      'k',
    );
    expect(fake.lastBody('POST', '/posts/42/flags'), {
      'reason': 'grimt',
      'ruleId': 2,
    });
    await api.reportIllegal(42, category: 'fraud', text: '');
    expect(
      fake.calls('POST', '/posts/42/reports').single.headers['Idempotency-Key'],
      isNotEmpty,
    );
    expect(fake.lastBody('POST', '/posts/42/reports'), {
      'category': 'fraud',
      'text': null,
    });
  });

  test('reactions: add, remove, who reacted', () async {
    final summary = {
      'postId': 42,
      'reactions': {
        'counts': [
          {'emoji': '🎉', 'count': 1, 'url': null, 'mine': true},
        ],
        'mine': '🎉',
      },
    };
    final fake = FakeTheta({
      'PUT /posts/42/reaction': (_) => jsonResponse(envelope(summary)),
      'DELETE /posts/42/reaction': (_) => jsonResponse(envelope(summary)),
      'GET /posts/42/reactions': (_) => jsonResponse(
        envelope([
          {
            'user': user(3, 'Bo'),
            'emoji': '🎉',
            'url': null,
            'createdAt': '2026-12-01T10:00:00.000Z',
          },
        ], page: page0),
      ),
    });
    final api = fake.api();
    final r = await api.setReaction(42, '🎉', add: true);
    expect(r.counts.single.mine, isTrue);
    expect(fake.lastBody('PUT', '/posts/42/reaction'), {'emoji': '🎉'});
    await api.setReaction(42, 'kage', add: false);
    expect(
      fake.calls('DELETE', '/posts/42/reaction').single.url.queryParameters,
      {'emoji': 'kage'},
    );
    final who = await api.whoReacted(42, emoji: '🎉');
    expect(who.items.single.user.name, 'Bo');
    final q = fake
        .calls('GET', '/posts/42/reactions')
        .single
        .url
        .queryParameters;
    expect(q['emoji'], '🎉');
    expect(q['limit'], '50');
  });

  test('participants, mark read, notifications read', () async {
    final fake = FakeTheta({
      'GET /posts/42/participants': (_) => jsonResponse(
        envelope({
          'users': [user(3, 'Bo')],
          'total': 1,
          'conversationId': null,
        }),
      ),
      'POST /posts/read': (_) => jsonResponse(envelope({'marked': 1})),
      'POST /notifications/read': (_) => jsonResponse(envelope({'count': 0})),
    });
    final api = fake.api();
    expect((await api.postParticipants(42)).users.single.id, 3);
    await api.markRead(42, DateTime.utc(2026, 12, 1, 11));
    expect(fake.lastBody('POST', '/posts/read'), {
      'marks': [
        {'id': 42, 'seenAt': '2026-12-01T11:00:00.000Z'},
      ],
    });
    await api.markPostNotificationsRead(42);
    expect(fake.lastBody('POST', '/notifications/read'), {'postId': 42});
  });

  test('poll vote and unvote', () async {
    final fake = FakeTheta({
      'PUT /posts/42/polls/5/vote': (_) =>
          jsonResponse(envelope(pollJson(myVotes: ['b2']))),
      'DELETE /posts/42/polls/5/vote': (_) =>
          jsonResponse(envelope(pollJson())),
    });
    final api = fake.api();
    final p = await api.votePoll(42, 5, ['b2']);
    expect(p.myVotes, ['b2']);
    expect(fake.lastBody('PUT', '/posts/42/polls/5/vote'), {
      'optionDigests': ['b2'],
    });
    expect((await api.removePollVote(42, 5)).voted, isFalse);
  });

  test('app card action', () async {
    final fake = FakeTheta({
      'POST /posts/42/card/actions/ok': (_) => jsonResponse(
        envelope({
          'appCard': {
            'externalId': 'x',
            'title': 'Færdig',
            'fields': [],
            'actions': [],
            'app': {'name': 'App'},
            'updatedAt': '2026-12-02T10:00:00.000Z',
          },
          'message': 'Gjort',
        }),
      ),
    });
    final r = await fake.api().appCardAction(42, 'ok');
    expect(r.appCard.title, 'Færdig');
    expect(r.message, 'Gjort');
  });

  test('comments: depth=1 paging and create', () async {
    final fake = FakeTheta({
      'GET /posts/42/comments': (_) => jsonResponse(
        envelope(
          [commentJson(100)],
          page: {...page0, 'hasMore': true, 'nextCursor': 'c2'},
        ),
      ),
      'POST /posts/100/comments': (_) => jsonResponse(
        envelope(commentJson(101, parentId: 100, depth: 1)),
        201,
      ),
    });
    final api = fake.api();
    final page = await api.fetchComments(42, directOnly: true, cursor: 'c1');
    expect(page.items.single.id, 100);
    expect(page.nextCursor, 'c2');
    final q = fake
        .calls('GET', '/posts/42/comments')
        .single
        .url
        .queryParameters;
    expect(q['depth'], '1');
    expect(q['cursor'], 'c1');
    final c = await api.createComment(
      100,
      bodyMarkdown: 'Svar til @[3]',
      attachments: [const AttachmentInput(8)],
      isAnonymous: true,
      idempotencyKey: 'k2',
    );
    expect(c.parentId, 100);
    expect(
      fake
          .calls('POST', '/posts/100/comments')
          .single
          .headers['Idempotency-Key'],
      'k2',
    );
    expect(fake.lastBody('POST', '/posts/100/comments'), {
      'bodyMarkdown': 'Svar til @[3]',
      'attachments': [
        {'uploadId': 8},
      ],
      'isAnonymous': true,
    });
  });

  test('group emojis, rules, folders, documents, mention search', () async {
    final fake = FakeTheta({
      'GET /groups/7/emojis': (_) => jsonResponse(
        envelope([
          {'id': 1, 'shortcode': 'kage', 'url': '/e/kage.png', 'uploadId': 2},
        ], page: page0),
      ),
      'GET /groups/7/rules': (_) => jsonResponse(
        envelope([
          {'id': 9, 'position': 2, 'title': 'Vær flink', 'body': null},
          {'id': 8, 'position': 1, 'title': 'Ingen spam', 'body': null},
        ]),
      ),
      'GET /groups/7/documents/folders': (_) => jsonResponse(
        envelope([
          {'id': 4, 'name': 'Referater', 'documentCount': 3},
        ]),
      ),
      'POST /groups/7/documents': (_) => jsonResponse(envelope({'id': 1}), 201),
      'GET /users': (_) =>
          jsonResponse(envelope([user(3, 'Bo Berg')], page: page0)),
    });
    final api = fake.api();
    expect((await api.groupEmojis('7')).single.shortcode, 'kage');
    expect((await api.groupRules('7')).map((r) => r.id), [8, 9]);
    expect((await api.documentFolders('7')).single.name, 'Referater');
    await api.addToDocuments('7', 55, null);
    expect(fake.lastBody('POST', '/groups/7/documents'), {
      'uploadId': 55,
      'folderId': null,
    });
    final people = await api.mentionCandidates('7', query: 'bo');
    expect(people.items.single.name, 'Bo Berg');
    final q = fake.calls('GET', '/users').single.url.queryParameters;
    expect(q['inGroup'], '7');
    expect(q['q'], 'bo');
  });

  test('link preview: a card, and notFound as none', () async {
    final fake = FakeTheta({
      'GET /link-previews': (req) =>
          req.url.queryParameters['url'] == 'https://ok.dk'
          ? jsonResponse(
              envelope({
                'url': 'https://ok.dk',
                'kind': 'external',
                'title': 'OK',
                'description': null,
                'imageUrl': null,
                'siteName': 'ok.dk',
              }),
            )
          : errorResponse(404, 'notFound'),
    });
    final api = fake.api();
    expect((await api.linkPreview('https://ok.dk'))!.title, 'OK');
    expect(await api.linkPreview('https://nej.dk'), isNull);
  });

  test('upload limits and a video ticket', () async {
    final fake = FakeTheta({
      'GET /meta': (_) => jsonResponse(
        envelope({
          'uploads': {
            'maxImageSizeKb': 10240,
            'maxVideoSizeKb': 512000,
            'maxAttachmentSizeKb': 20480,
            'maxImageMegapixels': 40,
            'authorizedExtensions': ['jpg'],
            'videoExtensions': ['.mp4', 'mov'],
            'videoHost': 'bunny',
            'videoTus': true,
          },
        }),
      ),
      'POST /uploads/video': (_) => jsonResponse(
        envelope({
          'upload': {
            'id': 77,
            'filename': 'a.mp4',
            'filesize': 10,
            'url': '',
            'status': 'processing',
          },
          'tus': {
            'endpoint': 'https://video.example/tus',
            'expires': 9999999999,
            'headers': {'AuthorizationSignature': 'sig', 'VideoId': 'v'},
          },
        }),
        201,
      ),
    });
    final api = fake.api();
    final limits = (await api.uploadLimits())!;
    expect(limits.videoTus, isTrue);
    expect(limits.videoExtensions, ['mp4', 'mov']);
    final t = await api.videoUploadTicket(
      filename: 'a.mp4',
      sha1: 'abc',
      filesize: 10,
      scope: const GroupUploadScope(7),
    );
    expect(t.upload.id, 77);
    expect(t.headers['VideoId'], 'v');
    expect(fake.lastBody('POST', '/uploads/video'), {
      'filename': 'a.mp4',
      'sha1': 'abc',
      'filesize': 10,
      'scope': {'type': 'group', 'id': 7},
    });
    expect(
      fake.calls('POST', '/uploads/video').single.headers['Idempotency-Key'],
      isNotEmpty,
    );
  });

  test('errors arrive as ApiException', () async {
    final fake = FakeTheta({
      'GET /posts/1': (_) => errorResponse(404, 'notFound', 'Findes ikke'),
    });
    expect(
      () => fake.api().fetchPost(1),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'notFound')),
    );
  });

  test('PollData reads votes and capabilities', () {
    final p = PollData.fromJson(pollJson(myVotes: ['a1']));
    expect(p.voted, isTrue);
    expect(p.canVote, isTrue);
    expect(p.isMultiple, isFalse);
  });
}
