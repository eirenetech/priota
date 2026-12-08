import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/notifications/models.dart';
import 'package:priota/features/notifications/mute_dialog.dart';
import 'package:priota/features/notifications/notifications_api.dart';
import 'package:priota/features/notifications/notifications_screen.dart';

import '../settings/harness.dart';

Map<String, dynamic> notificationJson(
  int id, {
  bool isRead = false,
  String text = 'Anna Andersen kommenterede dit opslag',
  String href = '/opslag/42',
  Map<String, dynamic> can = const {
    'markRead': true,
    'delete': true,
    'muteOptions': true,
  },
}) => {
  'id': id,
  'notificationType': 'post_replied',
  'isRead': isRead,
  'createdAt': DateTime.now()
      .subtract(const Duration(minutes: 5))
      .toUtc()
      .toIso8601String(),
  'text': text,
  'href': href,
  'template': {'key': 'post_replied', 'params': {}},
  'actor': userJson(2, 'Anna Andersen'),
  'otherActors': [],
  'uniqueActorCount': 1,
  'groupedIds': [id, id + 100],
  'notificationCount': 2,
  'unreadCount': isRead ? 0 : 2,
  'excerpt': 'Hej alle',
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'groupCoverImageUrl': null,
  'postId': 42,
  'commentId': null,
  'can': can,
  'reactionEmojis': [
    {'emoji': '❤️', 'url': null},
  ],
};

final muteOptionsJson = {
  'category': {'key': 'activity', 'push': true, 'inApp': true, 'email': false},
  'post': {'id': 42, 'excerpt': 'Fællesspisning', 'muted': false},
  'event': null,
  'group': {'id': 7, 'name': 'Naboerne', 'muted': false},
};

void main() {
  setUpHarness();

  group('NotificationsApi', () {
    test('notificationPage asks for unread only and parses', () async {
      final theta = FakeTheta(
        (req, path) => path == '/notifications'
            ? ok([
                notificationJson(1),
              ], page: pageInfo(next: 'c2', hasMore: true))
            : null,
      );
      final page = await theta.api().notificationPage(unreadOnly: true);
      final req = theta.last('/notifications', 'GET');
      expect(req.url.queryParameters['unreadOnly'], 'true');
      expect(req.url.queryParameters['limit'], '30');
      expect(page.items.single.text, startsWith('Anna'));
      expect(page.items.single.groupedIds, [1, 101]);
      expect(page.items.single.canMuteOptions, isTrue);
      expect(page.items.single.reactionEmojis.single.emoji, '❤️');
      expect(page.nextCursor, 'c2');

      await theta.api().notificationPage(cursor: 'c2');
      final second = theta.last('/notifications', 'GET');
      expect(second.url.queryParameters.containsKey('unreadOnly'), isFalse);
      expect(second.url.queryParameters['cursor'], 'c2');
    });

    test('read, unread, delete, read all send the ids', () async {
      final theta = FakeTheta((req, path) => ok({'okCount': 1}));
      final api = theta.api();
      await api.readNotifications([1, 2]);
      expect(FakeTheta.body(theta.last('/notifications/read')), {
        'ids': [1, 2],
      });
      await api.readAllNotifications();
      expect(FakeTheta.body(theta.last('/notifications/read')), {'all': true});
      await api.unreadNotifications([3]);
      expect(FakeTheta.body(theta.last('/notifications/unread', 'POST')), {
        'ids': [3],
      });
      await api.deleteNotifications([4, 5]);
      expect(FakeTheta.body(theta.last('/notifications/delete', 'POST')), {
        'ids': [4, 5],
      });
    });

    test('mute options: read and patch', () async {
      final theta = FakeTheta(
        (req, path) => path == '/notifications/9/mute-options'
            ? ok(muteOptionsJson)
            : null,
      );
      final o = await theta.api().notificationMuteOptions(9);
      expect(o.category!.key, 'activity');
      expect(o.category!.email, isFalse);
      expect(o.post!.excerpt, 'Fællesspisning');
      expect(o.event, isNull);
      expect(o.offersAny, isTrue);

      await theta.api().updateNotificationMuteOptions(9, {'post': true});
      final req = theta.last('/notifications/9/mute-options', 'PATCH');
      expect(FakeTheta.body(req), {'post': true});
    });
  });

  group('muteOptionsPatch', () {
    final o = NotificationMuteOptions.fromJson(muteOptionsJson);

    test('nothing touched sends nothing', () {
      expect(muteOptionsPatch(o, MuteDraft.of(o)), isNull);
    });

    test('a ticked channel turns it off; email starts off', () {
      final d = MuteDraft.of(o);
      expect(d.email, isTrue); // email is already off
      final patch = muteOptionsPatch(o, d.copyWith(push: true, group: true));
      expect(patch, {
        'category': {'push': false},
        'group': true,
      });
      // Unticking email turns it back on.
      expect(muteOptionsPatch(o, d.copyWith(email: false)), {
        'category': {'email': true},
      });
    });
  });

  group('NotificationsScreen', () {
    FakeTheta theta0({List<Map<String, dynamic>>? rows}) => FakeTheta((
      req,
      path,
    ) {
      if (path == '/notifications' && req.method == 'GET') {
        final unread = req.url.queryParameters['unreadOnly'] == 'true';
        final all =
            rows ??
            [
              notificationJson(1),
              notificationJson(2, isRead: true, text: 'Bo reagerede'),
            ];
        return ok(
          unread ? all.where((n) => n['isRead'] != true).toList() : all,
          page: pageInfo(),
        );
      }
      if (path == '/notifications/1/mute-options') {
        return req.method == 'GET' ? ok(muteOptionsJson) : ok(muteOptionsJson);
      }
      if (path.startsWith('/notifications/')) return ok({'okCount': 1});
      return null;
    });

    Future<FakeTheta> pump(WidgetTester tester, {FakeTheta? theta}) async {
      final t = theta ?? theta0();
      await pumpRoutes(
        tester,
        t,
        routes: [
          GoRoute(
            path: '/notifikationer',
            builder: (c, s) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/opslag/:id',
            builder: (c, s) => Text('post:${s.pathParameters['id']}'),
          ),
        ],
        location: '/notifikationer',
      );
      return t;
    }

    testWidgets('renders the server text, filter and mark all', (tester) async {
      final theta = await pump(tester);
      expect(find.text('Notifikationer'), findsOneWidget);
      expect(
        find.text('Anna Andersen kommenterede dit opslag'),
        findsOneWidget,
      );
      expect(find.text('Bo reagerede'), findsOneWidget);
      expect(find.text('Alle'), findsOneWidget);
      expect(find.text('Ulæste'), findsOneWidget);

      await tester.tap(find.text('Ulæste'));
      await tester.pumpAndSettle();
      expect(
        theta.last('/notifications', 'GET').url.queryParameters['unreadOnly'],
        'true',
      );
      expect(find.text('Bo reagerede'), findsNothing);

      await tester.tap(find.text('Marker alle som læst'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/notifications/read')), {'all': true});
    });

    testWidgets('a 400 px window lays out', (tester) async {
      await pumpRoutes(
        tester,
        theta0(),
        routes: [
          GoRoute(
            path: '/notifikationer',
            builder: (c, s) => const NotificationsScreen(),
          ),
        ],
        location: '/notifikationer',
        size: const Size(400, 800),
      );
      expect(find.text('Bo reagerede'), findsOneWidget);
    });

    testWidgets('empty unread list says so', (tester) async {
      await pump(
        tester,
        theta: theta0(rows: [notificationJson(2, isRead: true)]),
      );
      await tester.tap(find.text('Ulæste'));
      await tester.pumpAndSettle();
      expect(find.text('Ingen ulæste notifikationer'), findsOneWidget);
    });

    testWidgets(
      'marking the last unread row hides it and rolls back a failure',
      (tester) async {
        var write = Completer<http.Response>();
        final theta = FakeTheta(
          (req, path) => switch (path) {
            '/notifications' => ok([notificationJson(1)], page: pageInfo()),
            '/notifications/read' => write.future,
            _ => null,
          },
        );
        await pump(tester, theta: theta);
        await tester.tap(find.text('Ulæste'));
        await tester.pumpAndSettle();
        final row = find.text('Anna Andersen kommenterede dit opslag');
        final empty = find.text('Ingen ulæste notifikationer');

        Future<void> markRead() async {
          await tester.tap(find.byIcon(Icons.more_horiz));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Markér som læst'));
          await tester.pumpAndSettle();
          expect(row, findsNothing);
          expect(empty, findsOneWidget);
        }

        await markRead();
        write.complete(
          apiError('internal', 'Kunne ikke markere som læst', 500),
        );
        await tester.pumpAndSettle();
        expect(row, findsOneWidget);
        expect(empty, findsNothing);

        write = Completer<http.Response>();
        await markRead();
        write.complete(ok({'okCount': 1}));
        await tester.pumpAndSettle();
        expect(empty, findsOneWidget);
      },
    );

    testWidgets('mark all clears the unread view before the server replies', (
      tester,
    ) async {
      final write = Completer<http.Response>();
      var read = false;
      final theta = FakeTheta(
        (req, path) => switch (path) {
          '/notifications' => ok([
            if (!read) notificationJson(1),
          ], page: pageInfo()),
          '/notifications/read' => write.future,
          _ => null,
        },
      );
      await pump(tester, theta: theta);
      await tester.tap(find.text('Ulæste'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Marker alle som læst'));
      await tester.pumpAndSettle();
      final empty = find.text('Ingen ulæste notifikationer');
      expect(empty, findsOneWidget);

      read = true;
      write.complete(ok({'okCount': 1}));
      await tester.pumpAndSettle();
      expect(empty, findsOneWidget);
    });

    testWidgets('removing the last loaded unread row waits for the next page', (
      tester,
    ) async {
      final nextPage = Completer<http.Response>();
      final theta = FakeTheta((req, path) {
        if (path == '/notifications/read') return ok({'okCount': 1});
        if (path != '/notifications') return null;
        if (req.url.queryParameters['cursor'] == 'next') return nextPage.future;
        final unread = req.url.queryParameters['unreadOnly'] == 'true';
        return ok([
          notificationJson(1),
        ], page: pageInfo(next: unread ? 'next' : null, hasMore: unread));
      });
      await pump(tester, theta: theta);
      await tester.tap(find.text('Ulæste'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Markér som læst'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Anna Andersen kommenterede dit opslag'), findsNothing);
      expect(find.text('Ingen ulæste notifikationer'), findsNothing);

      nextPage.complete(
        ok([notificationJson(2, text: 'Næste ulæste')], page: pageInfo()),
      );
      await tester.pumpAndSettle();
      expect(find.text('Næste ulæste'), findsOneWidget);
    });

    testWidgets('deleting the last notification shows the empty list', (
      tester,
    ) async {
      await pump(tester, theta: theta0(rows: [notificationJson(1)]));
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Slet'));
      await tester.pumpAndSettle();
      expect(find.text('Ingen notifikationer endnu'), findsOneWidget);
    });

    testWidgets('tapping a row marks it read and opens its href', (
      tester,
    ) async {
      final theta = await pump(tester);
      await tester.tap(find.text('Ulæste'));
      await tester.pumpAndSettle();
      final router = GoRouter.of(
        tester.element(find.byType(NotificationsScreen)),
      );
      await tester.tap(find.text('Anna Andersen kommenterede dit opslag'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/notifications/read')), {
        'ids': [1, 101],
      });
      expect(find.text('post:42'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Ingen ulæste notifikationer'), findsOneWidget);
    });

    testWidgets('row menu: unread, delete, show less', (tester) async {
      final theta = await pump(tester);
      // Second row is read: offers "Markér som ulæst".
      await tester.tap(find.byIcon(Icons.more_horiz).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Markér som ulæst'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/notifications/unread')), {
        'ids': [2, 102],
      });

      await tester.tap(find.byIcon(Icons.more_horiz).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Slet'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/notifications/delete')), {
        'ids': [1, 101],
      });
      expect(find.text('Anna Andersen kommenterede dit opslag'), findsNothing);
    });

    testWidgets('show less dialog saves only what changed', (tester) async {
      final theta = theta0();
      await pumpScreen(
        tester,
        theta,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showNotificationMuteDialog(context, 1),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Vis mig mindre som dette'), findsOneWidget);
      // Ticking the group's box mutes the group.
      await tester.tap(find.byType(CheckboxListTile).last);
      await tester.pump();
      await tester.tap(find.text('Gem'));
      await tester.pumpAndSettle();
      final req = theta.last('/notifications/1/mute-options', 'PATCH');
      expect(FakeTheta.body(req), {'group': true});
    });
  });
}
