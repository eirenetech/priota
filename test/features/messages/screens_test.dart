import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/models.dart';

import 'harness.dart';

Json messagesPage(List<Json> rows, {String? prev}) => envelope(
  rows,
  page: page(prev: prev),
  meta: {'state': 's'},
);

void main() {
  setUpAll(setUpMessagesTests);
  setUp(resetPrefs);

  group('inbox', () {
    testWidgets('rows: title, last line, request, unread; opens a thread', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /conversations': (_) => envelope([
          conversationJson(
            5,
            unreadCount: 2,
            lastMessage: lastMessageJson('Ses i morgen?'),
          ),
          conversationJson(
            6,
            others: [user(3, 'Bo Berg')],
            lastMessage: lastMessageJson('Tak', isMine: true),
          ),
          conversationJson(
            7,
            others: [user(4, 'Carl Clausen')],
            isRequest: true,
            lastMessage: lastMessageJson('Køb billigt guld'),
          ),
          conversationJson(
            8,
            isGroup: true,
            name: 'Haveholdet',
            others: [user(2, 'Anna Andersen'), user(3, 'Bo Berg')],
            lastMessage: lastMessageJson(
              '',
              author: user(3, 'Bo Berg'),
              actionCode: 'user_left',
            ),
          ),
        ], page: page()),
        'GET /conversations/5': (_) => envelope(conversationJson(5)),
        'GET /conversations/5/messages': (_) =>
            messagesPage([messageJson(10, text: 'Ses i morgen?')]),
        'POST /conversations/5/read': (_) => envelope({'unreadCount': 0}),
        'GET /users/2/messaging': (_) => envelope({
          'canMessage': true,
          'reason': null,
          'conversationId': 5,
          'isRequest': false,
          'leftConversationId': null,
          'firstMessageIsRequest': false,
          'recipientReadOnly': false,
        }),
      });
      await pumpAt(tester, fake, '/beskeder');

      expect(find.text('Beskeder'), findsWidgets);
      expect(find.text('Anna Andersen'), findsOneWidget);
      expect(find.text('Ses i morgen?'), findsOneWidget);
      expect(find.text('2'), findsOneWidget); // the unread badge
      // A request says who wrote, never what.
      expect(find.text('Carl Clausen'), findsOneWidget);
      expect(find.text('Ny besked · åbn for at acceptere'), findsOneWidget);
      expect(find.text('Køb billigt guld'), findsNothing);
      // A group with a name, its count, and the system sentence.
      expect(find.textContaining('Haveholdet'), findsOneWidget);
      expect(find.textContaining('Haveholdet · 3'), findsOneWidget);
      expect(find.textContaining('forlod samtalen'), findsOneWidget);
      // My own last line goes through "Du: …".
      expect(find.textContaining('Du: '), findsOneWidget);

      await tester.tap(find.text('Anna Andersen'));
      await tester.pumpAndSettle();
      expect(fake.calls('GET', '/conversations/5/messages'), isNotEmpty);
      expect(find.text('Ses i morgen?'), findsWidgets);
      await unmount(tester);
    });

    testWidgets('Ulæste and a search ask the server, and search the text', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /conversations': (req) =>
            req.url.queryParameters['q'] == 'have' ||
                req.url.queryParameters['unreadOnly'] == 'true'
            ? envelope(<Json>[], page: page())
            : envelope([conversationJson(5)], page: page()),
        'GET /conversations/search': (_) => envelope([
          {
            'messageId': 41,
            'conversation': conversationJson(6, others: [user(3, 'Bo Berg')]),
            'createdAt': '2026-12-01T10:00:00Z',
            'author': user(3, 'Bo Berg'),
            'importedAuthorName': null,
            'isMine': false,
            'excerpt': 'vi ses i haven',
            'matchStart': 9,
            'matchLength': 5,
          },
        ], page: page()),
      });
      await pumpAt(tester, fake, '/beskeder');
      expect(find.text('Anna Andersen'), findsOneWidget);

      await tester.tap(find.text('Ulæste'));
      await tester.pumpAndSettle();
      expect(fake.log.last.url.queryParameters['unreadOnly'], 'true');
      expect(find.text('Ingen ulæste beskeder'), findsOneWidget);
      // The text search is off under Ulæste.
      expect(fake.calls('GET', '/conversations/search'), isEmpty);

      await tester.tap(find.text('Alle'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'have');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      final named = fake.calls('GET', '/conversations').last;
      expect(named.url.queryParameters['q'], 'have');
      expect(
        fake
            .calls('GET', '/conversations/search')
            .single
            .url
            .queryParameters['q'],
        'have',
      );
      expect(find.text('BESKEDER'), findsOneWidget); // the hits' heading
      expect(find.text('Bo Berg'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a failed inbox says so and retries', (tester) async {
      var fail = true;
      final fake = FakeTheta({
        'GET /conversations': (_) => fail
            ? errorResponse(500, 'internal', 'Fejl')
            : envelope([conversationJson(5)], page: page()),
      });
      await pumpAt(tester, fake, '/beskeder');
      expect(
        find.text('Beskederne kunne ikke hentes. Prøv igen.'),
        findsOneWidget,
      );
      fail = false;
      await tester.tap(find.text('Prøv igen'));
      await tester.pumpAndSettle();
      expect(find.text('Anna Andersen'), findsOneWidget);
      await unmount(tester);
    });
  });

  group('conversation', () {
    Map<String, Handler> threadRoutes({
      Json? conversation,
      List<Json>? rows,
      List<http.Request>? sent,
    }) => {
      'GET /conversations/5': (_) =>
          envelope(conversation ?? conversationJson(5)),
      'GET /conversations/5/messages': (_) => messagesPage(
        rows ??
            [
              messageJson(10, text: 'Hej Mia'),
              messageJson(11, text: 'Hej Anna', isMine: true),
              messageJson(
                12,
                kind: 'system',
                actionCode: 'renamed_conversation',
                actionText: 'Haven',
              ),
              messageJson(
                13,
                kind: 'system',
                actionCode: 'call_missed',
                call: {
                  'id': 1,
                  'kind': 'direct',
                  'media': 'audio',
                  'state': 'ended',
                  'endReason': 'missed',
                  'createdBy': 2,
                  'participantCount': 2,
                  'joined': false,
                },
              ),
              messageJson(
                14,
                text: 'Svar',
                replyToMessageId: 11,
                replyTo: {
                  'id': 11,
                  'author': user(1, 'Mia Madsen'),
                  'importedAuthorName': null,
                  'excerpt': 'Hej Anna',
                  'attachmentKind': null,
                },
                reactions: [
                  {'emoji': '❤️', 'count': 2, 'mine': true, 'url': null},
                ],
              ),
            ],
      ),
      'POST /conversations/5/read': (_) => envelope({'unreadCount': 0}),
      'POST /conversations/5/messages': (req) {
        sent?.add(req);
        return jsonResponse(
          envelope(messageJson(20, text: 'Nyt svar', isMine: true)),
          201,
        );
      },
      'GET /users/2/messaging': (_) => envelope({
        'canMessage': true,
        'reason': null,
        'conversationId': 5,
        'isRequest': false,
        'leftConversationId': null,
        'firstMessageIsRequest': false,
        'recipientReadOnly': true,
      }),
    };

    testWidgets('bubbles, system and call lines, quote, reactions; send', (
      tester,
    ) async {
      final sent = <http.Request>[];
      final fake = FakeTheta(threadRoutes(sent: sent));
      await pumpAt(tester, fake, '/beskeder/5');

      expect(find.text('Anna Andersen'), findsWidgets); // the app bar
      expect(find.text('Hej Mia'), findsOneWidget);
      expect(find.text('Hej Anna'), findsWidgets); // and in the quote
      expect(find.textContaining('ændrede samtalens navn'), findsOneWidget);
      expect(find.text('Mistet taleopkald'), findsOneWidget);
      expect(find.text('❤️'), findsOneWidget);
      // The other one cannot answer until verified.
      expect(find.textContaining('er ikke verificeret endnu'), findsOneWidget);
      // The read marker moved to the newest.
      expect(fake.bodyOf(fake.calls('POST', '/conversations/5/read').first), {
        'throughMessageId': 14,
      });

      await tester.enterText(find.byType(TextField).last, 'Nyt svar');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(sent, hasLength(1));
      expect(fake.bodyOf(sent.single), {'bodyMarkdown': 'Nyt svar'});
      expect(sent.single.headers['Idempotency-Key'], isNotEmpty);
      expect(find.text('Nyt svar'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a phone-wide window draws without overflow', (tester) async {
      final fake = FakeTheta({
        ...threadRoutes(),
        'GET /conversations': (_) => envelope([
          conversationJson(
            5,
            isGroup: true,
            name: 'Et meget langt navn på en gruppesamtale mellem naboer',
            unreadCount: 12,
            muted: true,
            lastMessage: lastMessageJson('Noget langt ' * 10),
          ),
        ], page: page()),
      });
      final router = await pumpAt(
        tester,
        fake,
        '/beskeder',
        size: const Size(400, 800),
      );
      expect(tester.takeException(), isNull);
      router.go('/beskeder/5');
      await tester.pumpAndSettle();
      expect(find.text('Hej Mia'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });

    testWidgets('reply from the message menu sends replyToMessageId', (
      tester,
    ) async {
      final sent = <http.Request>[];
      final fake = FakeTheta(threadRoutes(sent: sent));
      await pumpAt(tester, fake, '/beskeder/5');
      await tester.tap(
        find.byTooltip('Handlinger for besked fra Anna Andersen').first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Svar'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Annullér svar'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Ja!');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      expect(fake.bodyOf(sent.single)['replyToMessageId'], 14);
      await unmount(tester);
    });

    testWidgets('no composer where the server says no reply', (tester) async {
      final fake = FakeTheta(
        threadRoutes(
          conversation: conversationJson(5, can: {...allCan, 'reply': false}),
        ),
      );
      await pumpAt(tester, fake, '/beskeder/5');
      expect(find.text('Hej Mia'), findsOneWidget);
      expect(find.byTooltip('Send'), findsNothing);
      await unmount(tester);
    });

    testWidgets('a request shows the gate; accepting opens the thread', (
      tester,
    ) async {
      final fake = FakeTheta({
        ...threadRoutes(
          conversation: conversationJson(
            5,
            isRequest: true,
            addedBy: user(2, 'Anna Andersen'),
          ),
          rows: [
            messageJson(10, text: 'Må jeg låne din stige?'),
            messageJson(11, text: 'Det haster'),
          ],
        ),
        'POST /conversations/5/accept': (_) => envelope(conversationJson(5)),
      });
      await pumpAt(tester, fake, '/beskeder/5');
      expect(
        find.textContaining(
          RegExp('har sendt dig en besked|vil starte en gruppesamtale'),
        ),
        findsOneWidget,
      );
      expect(find.text('Må jeg låne din stige?'), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'\+\d+ (besked|beskeder) mere venter')),
        findsOneWidget,
      );
      expect(find.text('Ingen fælles grupper'), findsOneWidget);
      // Not read while a request.
      expect(fake.calls('POST', '/conversations/5/read'), isEmpty);
      expect(find.byTooltip('Send'), findsNothing);

      await tester.tap(find.text('Acceptér'));
      await tester.pumpAndSettle();
      expect(fake.calls('POST', '/conversations/5/accept'), hasLength(1));
      expect(find.byTooltip('Send'), findsOneWidget);
      expect(fake.calls('POST', '/conversations/5/read'), isNotEmpty);
      await unmount(tester);
    });

    testWidgets('a conversation that does not exist says so', (tester) async {
      final fake = FakeTheta({});
      await pumpAt(tester, fake, '/beskeder/404');
      expect(find.text('Samtalen findes ikke'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a non-numeric id is not found', (tester) async {
      final fake = FakeTheta({});
      await pumpAt(tester, fake, '/beskeder/abc');
      expect(find.text('Samtalen findes ikke'), findsOneWidget);
      expect(fake.log, isEmpty);
      await unmount(tester);
    });
  });

  group('new conversation', () {
    Json messaging({int? conversationId, bool request = true}) => {
      'canMessage': true,
      'reason': null,
      'conversationId': conversationId,
      'isRequest': null,
      'leftConversationId': null,
      'firstMessageIsRequest': request,
      'recipientReadOnly': false,
    };

    testWidgets('search, pick, see it is a request, send', (tester) async {
      final fake = FakeTheta({
        'GET /users': (_) => envelope([
          {
            ...user(2, 'Anna Andersen'),
            'sharedGroups': {
              'groups': [
                {'id': 7, 'slug': 'haven', 'name': 'Haven'},
              ],
              'total': 1,
            },
          },
        ], page: page()),
        'GET /users/2/messaging': (_) => envelope(messaging()),
        'POST /conversations': (_) =>
            jsonResponse(envelope(conversationJson(9)), 201),
        'GET /conversations/9': (_) => envelope(conversationJson(9)),
        'GET /conversations/9/messages': (_) =>
            messagesPage([messageJson(1, text: 'Hej Anna', isMine: true)]),
        'POST /conversations/9/read': (_) => envelope({'unreadCount': 0}),
      });
      await pumpAt(tester, fake, '/beskeder/ny');
      expect(find.text('Ny besked'), findsOneWidget);
      // Nobody picked yet: a group with a link is offered.
      expect(
        find.text('Vil du skrive med nogen der ikke er på Theta endnu?'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).first, 'ann');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(fake.calls('GET', '/users').single.url.queryParameters, {
        'q': 'ann',
        'messageableBy': 'me',
        'includeSelf': 'true',
        'limit': '100',
      });
      expect(find.textContaining('Haven'), findsOneWidget);
      await tester.tap(find.text('Anna Andersen'));
      await tester.pumpAndSettle();

      expect(fake.calls('GET', '/users/2/messaging'), hasLength(1));
      expect(
        find.textContaining('Din første besked er en anmodning'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).last, 'Hej Anna');
      await tester.pump();
      await tester.tap(find.byTooltip('Send'));
      await tester.pumpAndSettle();
      final post = fake.calls('POST', '/conversations').single;
      expect(fake.bodyOf(post), {
        'recipientUserIds': [2],
        'bodyMarkdown': 'Hej Anna',
      });
      expect(post.headers['Idempotency-Key'], isNotEmpty);
      // Lands in the new conversation.
      expect(fake.calls('GET', '/conversations/9/messages'), isNotEmpty);
      await unmount(tester);
    });

    for (final isGroup in [false, true]) {
      testWidgets(
        'recovers delayed reads after sending to a ${isGroup ? 'group' : 'private chat'}',
        (tester) async {
          var threadReads = 0;
          var visible = false;
          final conversation = conversationJson(
            9,
            isGroup: isGroup,
            lastMessage: {...lastMessageJson('Min første besked'), 'id': 42},
          );
          final fake = FakeTheta({
            'GET /users/2': (_) => envelope(user(2, 'Anna Andersen')),
            'GET /users/3': (_) => envelope(user(3, 'Bo Berg')),
            'GET /users/2/messaging': (_) =>
                envelope(messaging(request: false)),
            'GET /users/3/messaging': (_) =>
                envelope(messaging(request: false)),
            'GET /conversations/with': (_) => envelope(<String, dynamic>{}),
            'POST /conversations': (_) =>
                jsonResponse(envelope(conversation), 201),
            'GET /conversations/9': (_) =>
                errorResponse(404, 'notFound', 'Samtalen findes ikke'),
            'GET /conversations/9/messages': (_) {
              if (++threadReads == 1) {
                return errorResponse(404, 'notFound', 'Samtalen findes ikke');
              }
              return messagesPage([
                if (visible)
                  messageJson(42, text: 'Min første besked', isMine: true),
              ]);
            },
            'POST /conversations/9/read': (_) => envelope({'unreadCount': 0}),
          });
          await pumpAt(
            tester,
            fake,
            '/beskeder/ny?${isGroup ? 'til-ids=2,3' : 'til-id=2'}',
          );
          await tester.enterText(
            find.byType(TextField).last,
            'Min første besked',
          );
          await tester.pump();
          await tester.tap(find.byTooltip('Send'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          expect(
            find.text('Beskeden er sendt. Åbner samtalen…'),
            findsOneWidget,
          );
          expect(find.text('Min første besked'), findsOneWidget);
          expect(find.text('Samtalen findes ikke'), findsNothing);
          if (isGroup) {
            await tester.pumpAndSettle();
            expect(
              find.text(
                'Beskeden er sendt, men samtalen kunne ikke hentes endnu.',
              ),
              findsOneWidget,
            );
            visible = true;
            await tester.pump(const Duration(seconds: 3));
          } else {
            await tester.pump(const Duration(milliseconds: 250));
            expect(threadReads, 2);
            expect(
              find.text('Beskeden er sendt. Åbner samtalen…'),
              findsOneWidget,
            );
            visible = true;
          }
          await tester.pumpAndSettle();
          expect(find.text('Min første besked'), findsOneWidget);
          expect(fake.calls('POST', '/conversations'), hasLength(1));
          await unmount(tester);
        },
      );
    }

    testWidgets('?til-id= with an existing 1:1 goes straight there', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /users/2': (_) => envelope(user(2, 'Anna Andersen')),
        'GET /users/2/messaging': (_) =>
            envelope(messaging(conversationId: 5, request: false)),
        'GET /conversations/5': (_) => envelope(conversationJson(5)),
        'GET /conversations/5/messages': (_) =>
            messagesPage([messageJson(10, text: 'Gammel tråd')]),
        'POST /conversations/5/read': (_) => envelope({'unreadCount': 0}),
      });
      await pumpAt(tester, fake, '/beskeder/ny?til-id=2');
      expect(find.text('Gammel tråd'), findsOneWidget);
      expect(fake.calls('POST', '/conversations'), isEmpty);
      await unmount(tester);
    });

    testWidgets('several people: the conversation with them is looked up', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /users/2': (_) => envelope(user(2, 'Anna Andersen')),
        'GET /users/3': (_) => envelope(user(3, 'Bo Berg')),
        'GET /users/2/messaging': (_) => envelope(messaging(request: false)),
        'GET /users/3/messaging': (_) => envelope(messaging(request: false)),
        'GET /conversations/with': (_) =>
            envelope({'conversationId': 8, 'leftConversationId': null}),
      });
      await pumpAt(tester, fake, '/beskeder/ny?til-ids=2,3');
      expect(
        fake
            .calls('GET', '/conversations/with')
            .single
            .url
            .queryParameters['userIds'],
        '2,3',
      );
      expect(find.text('I har allerede en samtale'), findsOneWidget);
      expect(find.text('Gå til samtale'), findsOneWidget);
      expect(find.byTooltip('Send'), findsNothing);
      await unmount(tester);
    });

    testWidgets('someone who takes no messages from strangers is refused', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /users/2': (_) => envelope(user(2, 'Anna Andersen')),
        'GET /users/2/messaging': (_) => envelope({
          ...messaging(),
          'canMessage': false,
          'reason': 'no_shared_group',
        }),
      });
      await pumpAt(tester, fake, '/beskeder/ny?til-id=2');
      expect(
        find.text(
          'Beskeder går kun mellem folk, der deler mindst én gruppe, og det gør I ikke.',
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Send'), findsNothing);
      await unmount(tester);
    });
  });

  group('other pages', () {
    testWidgets('Om samtalen lists people with shared groups and tenure', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /conversations/5': (_) => envelope(
          conversationJson(
            5,
            sharedGroups: [
              {
                'group': {'id': 7, 'slug': 'haven', 'name': 'Haven'},
                'members': [
                  {
                    'user': user(2, 'Anna Andersen'),
                    'joinedAt': DateTime.now()
                        .subtract(const Duration(days: 400))
                        .toUtc()
                        .toIso8601String(),
                  },
                ],
              },
            ],
          ),
        ),
      });
      await pumpAt(tester, fake, '/beskeder/om/5');
      expect(find.text('Om samtalen'), findsOneWidget);
      expect(find.text('Deltagere'), findsOneWidget);
      expect(find.text('I er begge medlemmer af '), findsOneWidget);
      expect(find.text('Haven'), findsOneWidget);
      expect(find.textContaining('Haven · '), findsOneWidget);
      expect(find.text('Slå lyd fra'), findsOneWidget);
      expect(find.text('Forlad samtalen'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('/beskeder/send refuses a link that is not Theta\'s own', (
      tester,
    ) async {
      final fake = FakeTheta({});
      await pumpAt(tester, fake, '/beskeder/send?del=https://evil.example');
      expect(find.text('Linket kan ikke deles herfra.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('/beskeder/send offers recent people and sends the link', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /conversations': (_) =>
            envelope([conversationJson(5)], page: page()),
        'GET /users/2/messaging': (_) => envelope({
          'canMessage': true,
          'reason': null,
          'conversationId': 5,
          'isRequest': false,
          'leftConversationId': null,
          'firstMessageIsRequest': false,
          'recipientReadOnly': false,
        }),
        'POST /conversations/5/messages': (_) =>
            jsonResponse(envelope(messageJson(30, isMine: true)), 201),
      });
      await pumpAt(tester, fake, '/beskeder/send?del=/opslag/42');
      expect(find.text('Send opslag som besked'), findsOneWidget);
      expect(find.text('Seneste'), findsOneWidget);
      await tester.tap(find.text('Anna Andersen'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining(RegExp('^Send til ')));
      await tester.pumpAndSettle();
      final post = fake.calls('POST', '/conversations/5/messages').single;
      expect(fake.bodyOf(post)['bodyMarkdown'], endsWith('/opslag/42'));
      await unmount(tester);
    });

    testWidgets('/gruppe-kanal/:slug opens the group chat\'s conversation', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /groups/haven': (_) => envelope({
          'id': 7,
          'slug': 'haven',
          'name': 'Haven',
          'privacyLevel': 'public_group',
          'memberCount': 12,
          'viewerMembership': {'status': 'active', 'role': 'member'},
          'can': {'readContent': true},
        }),
        'GET /groups/haven/chat': (_) => envelope({
          'conversationId': 5,
          'messageCount': null,
          'can': {'create': false},
        }),
        'GET /conversations/5': (_) => envelope(
          conversationJson(
            5,
            isGroup: true,
            group: {'id': 7, 'slug': 'haven', 'name': 'Haven'},
            others: [user(2, 'Anna Andersen'), user(3, 'Bo Berg')],
          ),
        ),
        'GET /conversations/5/messages': (_) =>
            messagesPage([messageJson(10, text: 'Velkommen i chatten')]),
        'POST /conversations/5/read': (_) => envelope({'unreadCount': 0}),
      });
      await pumpAt(tester, fake, '/gruppe-kanal/haven');
      expect(find.text('Velkommen i chatten'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('/gruppe-kanal/:slug without a chat offers it to an admin', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /groups/haven': (_) => envelope({
          'id': 7,
          'slug': 'haven',
          'name': 'Haven',
          'privacyLevel': 'public_group',
          'memberCount': 12,
          'viewerMembership': {'status': 'active', 'role': 'admin'},
          'can': {'readContent': true},
        }),
        'GET /groups/haven/chat': (_) => envelope({
          'conversationId': null,
          'messageCount': null,
          'can': {'create': true},
        }),
      });
      await pumpAt(tester, fake, '/gruppe-kanal/haven');
      expect(find.text('Slå til'), findsOneWidget);
      await unmount(tester);
    });
  });
}
