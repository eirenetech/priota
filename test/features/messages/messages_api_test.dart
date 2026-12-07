import 'package:flutter_test/flutter_test.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/messages/messages_api.dart';
import 'package:priota/features/messages/models.dart';

import 'harness.dart';

ApiClient apiFor(FakeTheta fake) =>
    ApiClient(httpClient: fake.client)..token = 'tok';

void main() {
  group('inbox and search', () {
    test('GET /conversations with filters, parsed with the roster', () async {
      final fake = FakeTheta({
        'GET /conversations': (_) => envelope([
          conversationJson(
            5,
            isGroup: true,
            others: [user(2, 'Anna'), user(3, 'Bo')],
            sharedGroups: [
              {
                'group': {'id': 7, 'slug': 'haven', 'name': 'Haven'},
                'members': [
                  {'user': user(2, 'Anna'), 'joinedAt': '2026-01-01T00:00:00Z'},
                ],
              },
            ],
            muted: true,
          ),
        ], page: page(next: 'c2', hasMore: true)),
      });
      final res = await apiFor(
        fake,
      ).inbox(unreadOnly: true, query: 'ann', cursor: 'c1');
      final q = fake.log.single.url.queryParameters;
      expect(q['unreadOnly'], 'true');
      expect(q['q'], 'ann');
      expect(q['cursor'], 'c1');
      expect(q['kinds'], 'post_card');
      expect(res.nextCursor, 'c2');
      final c = res.items.single;
      expect(c.participants.length, 3);
      expect(c.self?.id, 1);
      expect(c.participantCount, 3);
      expect(c.sharedGroups.single.group.slug, 'haven');
      expect(c.sharedGroups.single.members.single.joinedAt, isNotNull);
      expect(c.isMuted, isTrue);
      expect(c.canDo('mute'), isTrue);
    });

    test('a timed mute that has ended is over', () {
      final c = Conversation.fromJson(
        conversationJson(5, muted: true, mutedUntil: '2020-01-01T00:00:00Z'),
      );
      expect(c.isMuted, isFalse);
    });

    test('GET /conversations/search parses hits', () async {
      final fake = FakeTheta({
        'GET /conversations/search': (_) => envelope([
          {
            'messageId': 41,
            'conversation': conversationJson(5),
            'createdAt': '2026-12-01T10:00:00Z',
            'author': user(2, 'Anna'),
            'importedAuthorName': null,
            'isMine': false,
            'excerpt': 'vi ses i haven',
            'matchStart': 9,
            'matchLength': 5,
          },
        ], page: page(next: 'n', hasMore: true)),
      });
      final res = await apiFor(fake).searchMessages('haven', cursor: 'x');
      expect(fake.log.single.url.queryParameters, {
        'q': 'haven',
        'cursor': 'x',
      });
      expect(res.items.single.messageId, 41);
      expect(res.items.single.conversation.id, 5);
      expect(res.items.single.matchLength, 5);
      expect(res.hasMore, isTrue);
    });
  });

  group('messages', () {
    test('GET …/messages with before/after/ifChanged and meta', () async {
      final fake = FakeTheta({
        'GET /conversations/5/messages': (_) => envelope(
          [messageJson(10), messageJson(11)],
          page: page(prev: 'p'),
          meta: {'state': 's1', 'pollAfterMs': 1500},
        ),
      });
      final api = apiFor(fake);
      final res = await api.messagePage(
        5,
        after: 9,
        limit: 20,
        ifChanged: 's0',
      );
      final q = fake.log.single.url.queryParameters;
      expect(q['after'], '9');
      expect(q['limit'], '20');
      expect(q['ifChanged'], 's0');
      expect(q['kinds'], 'post_card');
      expect(q.containsKey('before'), isFalse);
      expect(res.items.map((m) => m.id), [10, 11]);
      expect(res.prevCursor, 'p');
      expect(res.state, 's1');
      expect(res.pollAfterMs, 1500);
      expect(res.unchanged, isFalse);

      await api.messagePage(5, before: 10);
      expect(fake.log.last.url.queryParameters['before'], '10');
    });

    test('an unchanged answer (data null) says so', () async {
      final fake = FakeTheta({
        'GET /conversations/5/messages': (_) =>
            envelope(null, meta: {'unchanged': true, 'state': 's1'}),
      });
      final res = await apiFor(fake).messagePage(5, after: 9, ifChanged: 's1');
      expect(res.unchanged, isTrue);
      expect(res.items, isEmpty);
    });

    test('POST …/messages sends body, reply, attachments and a key', () async {
      final fake = FakeTheta({
        'POST /conversations/5/messages': (_) => jsonResponse(
          envelope(
            messageJson(12, isMine: true, text: 'Hej'),
            meta: {
              'sideEffects': {'conversationAccepted': true},
            },
          ),
          201,
        ),
      });
      final sent = await apiFor(fake).postMessage(
        5,
        bodyMarkdown: 'Hej',
        replyToMessageId: 10,
        attachments: [
          {'uploadId': 3, 'kind': 'image'},
        ],
        idempotencyKey: 'k1',
      );
      final req = fake.log.single;
      expect(req.headers['Idempotency-Key'], 'k1');
      expect(fake.bodyOf(req), {
        'bodyMarkdown': 'Hej',
        'replyToMessageId': 10,
        'attachments': [
          {'uploadId': 3, 'kind': 'image'},
        ],
      });
      expect(sent.message.id, 12);
      expect(sent.accepted, isTrue);
    });

    test('PATCH /messages/{id}, DELETE, reactions and reactors', () async {
      final fake = FakeTheta({
        'PATCH /messages/12': (r) => envelope(
          messageJson(
            12,
            isMine: true,
            text: 'Nyt',
            editedAt: '2026-12-01T11:00:00Z',
          ),
        ),
        'DELETE /messages/12': (_) => jsonResponse(null, 204),
        'PUT /messages/12/reactions/👍': (_) => envelope({
          'messageId': 12,
          'reactions': [
            {'emoji': '👍', 'count': 1, 'mine': true, 'url': null},
          ],
        }),
        'DELETE /messages/12/reactions/👍': (_) =>
            envelope({'messageId': 12, 'reactions': <Json>[]}),
        'GET /messages/12/reactions': (_) => envelope([
          {
            'user': user(2, 'Anna'),
            'emoji': '❤️',
            'url': null,
            'createdAt': '2026-12-01T10:00:00Z',
          },
        ], page: page()),
      });
      final api = apiFor(fake);
      final edited = await api.editMessage(12, 'Nyt');
      expect(fake.bodyOf(fake.log.last), {'bodyMarkdown': 'Nyt'});
      expect(edited.editedAt, isNotNull);
      await api.deleteMessage(12);
      expect(fake.log.last.method, 'DELETE');
      final added = await api.addReaction(12, '👍');
      expect(added.single['mine'], true);
      expect(
        fake.log.last.url.path,
        endsWith('/messages/12/reactions/%F0%9F%91%8D'),
      );
      expect(await api.removeReaction(12, '👍'), isEmpty);
      final who = await api.reactors(12);
      expect(who.items.single.emoji, '❤️');
    });
  });

  group('one conversation', () {
    test('read, unread, mute, rename, people, leave, rejoin, answer', () async {
      final conv = conversationJson(5, isGroup: true);
      final fake = FakeTheta({
        'GET /conversations/5': (_) => envelope(conv),
        'POST /conversations/5/read': (_) => envelope({'unreadCount': 0}),
        'POST /conversations/5/unread': (_) => envelope({'unreadCount': 1}),
        'PATCH /conversations/5/participation': (_) => envelope({}),
        'PATCH /conversations/5': (_) =>
            envelope({...conv, 'name': 'Haveholdet'}),
        'POST /conversations/5/participants': (_) => envelope(conv),
        'DELETE /conversations/5/participants/3': (_) => envelope(conv),
        'POST /conversations/5/leave': (_) => envelope(conv),
        'POST /conversations/5/rejoin': (_) => envelope(conv),
        'POST /conversations/5/accept': (_) => envelope(conv),
        'POST /conversations/5/decline': (_) => envelope(conv),
        'GET /conversations/with': (_) =>
            envelope({'conversationId': null, 'leftConversationId': 8}),
      });
      final api = apiFor(fake);
      expect((await api.conversation(5)).id, 5);
      expect(fake.log.last.url.queryParameters['kinds'], 'post_card');

      expect(await api.markRead(5, 12), 0);
      expect(fake.bodyOf(fake.log.last), {'throughMessageId': 12});
      await api.markRead(5, null);
      expect(fake.bodyOf(fake.log.last), <String, dynamic>{});
      expect(await api.markUnread(5), 1);

      await api.mute(5, hours: 8);
      final muted = fake.bodyOf(fake.log.last);
      expect(muted['muted'], true);
      final until = DateTime.parse(muted['mutedUntil'] as String);
      expect(
        until.difference(DateTime.now().toUtc()).inMinutes,
        closeTo(8 * 60, 2),
      );
      await api.mute(5);
      expect(fake.bodyOf(fake.log.last), {'muted': true});
      await api.unmute(5);
      expect(fake.bodyOf(fake.log.last), {'muted': false});
      await api.setPostCardPush(5, false);
      expect(fake.bodyOf(fake.log.last), {'postCardPush': false});

      expect(
        (await api.renameConversation(5, 'Haveholdet')).name,
        'Haveholdet',
      );
      expect(fake.bodyOf(fake.log.last), {'name': 'Haveholdet'});
      await api.renameConversation(5, null);
      expect(fake.bodyOf(fake.log.last), {'name': null});

      await api.addParticipants(5, [3, 4]);
      expect(fake.bodyOf(fake.log.last), {
        'userIds': [3, 4],
      });
      await api.removeParticipant(5, 3);
      await api.leaveConversation(5);
      await api.rejoinConversation(5);
      await api.acceptRequest(5);
      await api.declineRequest(5);
      expect(fake.calls('POST', '/conversations/5/decline'), hasLength(1));

      final w = await api.conversationsWith([2, 3]);
      expect(fake.log.last.url.queryParameters['userIds'], '2,3');
      expect(w.leftConversationId, 8);
    });

    test('POST /conversations starts one (group with a name)', () async {
      final fake = FakeTheta({
        'POST /conversations': (_) =>
            jsonResponse(envelope(conversationJson(9, isGroup: true)), 201),
      });
      final c = await apiFor(fake).startConversation(
        recipientUserIds: const [],
        name: 'Naboer',
        startAsGroup: true,
        idempotencyKey: 'k',
      );
      expect(c.id, 9);
      expect(fake.log.single.headers['Idempotency-Key'], 'k');
      expect(fake.bodyOf(fake.log.single), {
        'recipientUserIds': <int>[],
        'name': 'Naboer',
        'startAsGroup': true,
      });
    });
  });

  group('reports, blocks, people, links, group chat', () {
    test('report targets and a report', () async {
      final fake = FakeTheta({
        'GET /conversations/5/report-targets': (_) => envelope({
          'user': user(2, 'Anna'),
          'groups': [
            {'id': 7, 'slug': 'haven', 'name': 'Haven'},
          ],
          'toStaff': false,
          'alreadyReported': false,
          'alreadyReportedIllegal': false,
          'can': {'report': true, 'reportIllegal': true},
        }),
        'POST /conversations/5/reports': (_) =>
            jsonResponse(envelope({'blocked': true, 'declined': false}), 201),
      });
      final api = apiFor(fake);
      final t = await api.reportTargets(5, userId: 2);
      expect(fake.log.last.url.queryParameters['userId'], '2');
      expect(t.groups.single.id, 7);
      expect(t.canReportIllegal, isTrue);
      final r = await api.reportSender(
        5,
        userId: 2,
        groupId: 7,
        reason: 'spam',
        block: true,
      );
      expect(fake.bodyOf(fake.log.last), {
        'userId': 2,
        'groupId': 7,
        'reason': 'spam',
        'block': true,
      });
      expect(r.blocked, isTrue);
    });

    test('blocks: list, isBlocked across pages, block and unblock', () async {
      var n = 0;
      final fake = FakeTheta({
        'GET /me/blocks': (r) => ++n == 1
            ? envelope([
                {'user': user(3, 'Bo'), 'createdAt': '2026-01-01T00:00:00Z'},
              ], page: page(next: 'b2', hasMore: true))
            : envelope([
                {'user': user(2, 'Anna'), 'createdAt': '2026-01-01T00:00:00Z'},
              ], page: page()),
        'PUT /me/blocks/2': (_) => envelope({}),
        'DELETE /me/blocks/2': (_) => jsonResponse(null, 204),
      });
      final api = apiFor(fake);
      expect(await api.isBlocked(2), isTrue);
      expect(fake.log.last.url.queryParameters['cursor'], 'b2');
      await api.blockUser(2);
      await api.unblockUser(2);
      expect(fake.calls('DELETE', '/me/blocks/2'), hasLength(1));
    });

    test(
      'people: recipients, group members, messaging, post participants',
      () async {
        final fake = FakeTheta({
          'GET /users': (_) => envelope([
            {
              ...user(2, 'Anna'),
              'sharedGroups': {
                'groups': [
                  {'id': 7, 'slug': 'haven', 'name': 'Haven'},
                ],
                'total': 1,
              },
            },
          ], page: page()),
          'GET /users/2': (_) => envelope(user(2, 'Anna')),
          'GET /users/2/messaging': (_) => envelope({
            'canMessage': false,
            'reason': 'recipient_setting',
            'conversationId': null,
            'isRequest': null,
            'leftConversationId': null,
            'firstMessageIsRequest': true,
            'recipientReadOnly': false,
          }),
          'GET /posts/42/participants': (_) => envelope({
            'users': [user(2, 'Anna')],
            'total': 3,
            'conversationId': null,
          }),
        });
        final api = apiFor(fake);
        final found = await api.searchRecipients('an', includeSelf: true);
        final q = fake.log.last.url.queryParameters;
        expect(q['q'], 'an');
        expect(q['messageableBy'], 'me');
        expect(q['includeSelf'], 'true');
        expect(found.items.single.sharedGroupNames, ['Haven']);
        await api.groupRecipients('haven');
        expect(fake.log.last.url.queryParameters['inGroup'], 'haven');
        expect((await api.userSummary(2)).name, 'Anna');
        final m = await api.userMessaging(2);
        expect(m.canMessage, isFalse);
        expect(m.reason, 'recipient_setting');
        final p = await api.postParticipants(42);
        expect(p.total, 3);
      },
    );

    test('invite link: shown, made, replaced, revoked', () async {
      final fake = FakeTheta({
        'GET /conversations/5/invite-link': (_) => envelope({
          'id': 1,
          'conversationId': 5,
          'createdBy': null,
          'createdAt': '2026-12-01T10:00:00Z',
          'joinCount': 2,
        }),
        'POST /conversations/5/invite-link': (_) => jsonResponse(
          envelope({
            'id': 2,
            'conversationId': 5,
            'createdBy': null,
            'createdAt': '2026-12-01T10:00:00Z',
            'joinCount': 0,
          }),
          201,
        ),
        'POST /conversations/5/invite-link/link': (_) =>
            envelope({'url': 'https://app.theta.dk/s/abc'}),
        'DELETE /conversations/5/invite-link': (_) =>
            errorResponse(404, 'notFound', 'Ingen'),
      });
      final api = apiFor(fake);
      final shown = await api.inviteLink(5);
      expect(shown!.url, 'https://app.theta.dk/s/abc');
      expect(shown.joinCount, 2);
      await api.inviteLink(5, make: true, replace: true);
      expect(
        fake.bodyOf(fake.calls('POST', '/conversations/5/invite-link').single),
        {'replace': true},
      );
      // A link already gone counts as revoked.
      await api.revokeInviteLink(5);
    });

    test('no invite link answers null', () async {
      final fake = FakeTheta({
        'GET /conversations/5/invite-link': (_) => envelope(null),
      });
      expect(await apiFor(fake).inviteLink(5), isNull);
      expect(fake.log, hasLength(1));
    });

    test('group chat: read and turn on', () async {
      final fake = FakeTheta({
        'GET /groups/haven/chat': (_) => envelope({
          'conversationId': null,
          'messageCount': null,
          'can': {'create': true},
        }),
        'PUT /groups/haven/chat': (_) => envelope({
          'conversationId': 77,
          'messageCount': null,
          'can': {'create': false},
        }),
      });
      final api = apiFor(fake);
      final chat = await api.groupChat('haven');
      expect(chat.conversationId, isNull);
      expect(chat.canCreate, isTrue);
      expect((await api.createGroupChat('haven')).conversationId, 77);
    });
  });

  test('message details read from raw', () {
    final m = Message.fromJson(
      messageJson(
        4,
        kind: 'system',
        actionCode: 'call_missed',
        call: {
          'id': 1,
          'kind': 'direct',
          'media': 'video',
          'state': 'ended',
          'endReason': 'missed',
          'createdBy': 2,
          'participantCount': 2,
          'joined': false,
        },
      ),
    );
    expect(m.actionCode, 'call_missed');
    expect(m.call!.media, 'video');
    expect(m.call!.endReason, 'missed');
    expect(m.isPublished, isTrue);
  });
}
