import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:priota/features/reports/reports_api.dart';
import 'package:priota/features/reports/routes.dart';

import '../settings/harness.dart';

Map<String, dynamic> postWith(
  int id, {
  bool flag = true,
  bool illegal = true,
}) => {
  'id': id,
  'group': {'id': 2, 'slug': 'naboer', 'name': 'Naboerne'},
  'author': userJson(5, 'Bo'),
  'title': 'Et opslag',
  'excerpt': 'Hej',
  'attachments': [],
  'polls': [],
  'reactions': {'counts': []},
  'can': {'flag': flag, 'reportIllegal': illegal},
};

Map<String, dynamic> decisionJson({
  Map<String, dynamic> params = const {},
  int? postId = 42,
  int? commentId,
}) => {
  'id': 77,
  'notificationType': 'postRejected',
  'isRead': true,
  'createdAt': '2026-12-01T10:00:00.000Z',
  'text': 'Dit opslag er skjult',
  'href': '/afgoerelser/77',
  'template': {'key': 'postRejected', 'params': params},
  'actor': null,
  'otherActors': [],
  'uniqueActorCount': 0,
  'groupedIds': [77],
  'notificationCount': 1,
  'unreadCount': 0,
  'excerpt': 'Det jeg skrev',
  'group': {'id': 2, 'slug': 'naboer', 'name': 'Naboerne'},
  'groupCoverImageUrl': null,
  'postId': postId,
  'commentId': commentId,
  'can': {},
};

void main() {
  setUpHarness();

  group('ReportsApi', () {
    test(
      'reportIllegalContent posts the category with an idempotency key',
      () async {
        final theta = FakeTheta(
          (req, path) => ok({'id': 1, 'status': 'pending'}),
        );
        await theta.api().reportIllegalContent(
          5,
          category: 'fraud',
          text: 'svindel',
        );
        final r = theta.last('/posts/5/reports', 'POST');
        expect(FakeTheta.body(r), {'category': 'fraud', 'text': 'svindel'});
        expect(r.headers['Idempotency-Key'], isNotEmpty);
      },
    );

    test('flagPost posts reason and rule', () async {
      final theta = FakeTheta((req, path) => ok({'id': 1}));
      await theta.api().flagPost(5, reason: 'spam', ruleId: 3);
      final r = theta.last('/posts/5/flags', 'POST');
      expect(FakeTheta.body(r), {'reason': 'spam', 'ruleId': 3});
      expect(r.headers['Idempotency-Key'], isNotEmpty);
    });

    test('reportGroup posts the reason', () async {
      final theta = FakeTheta(
        (req, path) => ok({'id': 1, 'status': 'pending'}),
      );
      await theta.api().reportGroup('9', reason: 'spam', text: null);
      expect(FakeTheta.body(theta.last('/groups/9/reports', 'POST')), {
        'reason': 'spam',
        'text': null,
      });
    });

    test('groupRules parses the rules', () async {
      final theta = FakeTheta(
        (req, path) => ok([
          {'id': 1, 'position': 1, 'title': 'Vær flink', 'body': null},
        ], page: pageInfo()),
      );
      final rules = await theta.api().groupRules('2');
      expect(rules.single.title, 'Vær flink');
      expect(theta.last('/groups/2/rules').url.queryParameters['limit'], '50');
    });

    test('reportTargets and reportPerson', () async {
      final theta = FakeTheta((req, path) {
        if (path == '/conversations/4/report-targets') {
          return ok({
            'user': userJson(7, 'Ole'),
            'groups': [
              {'id': 2, 'slug': 'naboer', 'name': 'Naboerne'},
            ],
            'toStaff': false,
            'alreadyReported': false,
            'alreadyReportedIllegal': true,
            'can': {'report': true, 'reportIllegal': false},
          });
        }
        if (path == '/conversations/4/reports') {
          return ok({'blocked': true, 'declined': false});
        }
        return null;
      });
      final api = theta.api();
      final targets = await api.reportTargets(4, userId: 7);
      expect(
        theta.last('/conversations/4/report-targets').url.queryParameters,
        {'userId': '7'},
      );
      expect(targets.user!.name, 'Ole');
      expect(targets.groups.single.id, 2);
      expect(targets.alreadyReportedIllegal, isTrue);
      expect(targets.canReport, isTrue);
      expect(targets.canReportIllegal, isFalse);

      final result = await api.reportPerson(
        4,
        userId: 7,
        groupId: 2,
        block: true,
      );
      expect(result.blocked, isTrue);
      final r = theta.last('/conversations/4/reports', 'POST');
      expect(FakeTheta.body(r), {'userId': 7, 'groupId': 2, 'block': true});
      expect(r.headers['Idempotency-Key'], isNotEmpty);
    });

    test('notificationById and sendFeedback', () async {
      final theta = FakeTheta((req, path) {
        if (path == '/notifications/77') return ok(decisionJson());
        if (path == '/feedback') return ok({'id': 1});
        return null;
      });
      final api = theta.api();
      final n = await api.notificationById(77);
      expect(n.type, 'postRejected');
      await api.sendFeedback(message: 'Godt', clientInfo: 'Priota/0.1 · Linux');
      final r = theta.last('/feedback', 'POST');
      expect(FakeTheta.body(r), {
        'message': 'Godt',
        'imageUploadIds': [],
        'clientInfo': 'Priota/0.1 · Linux',
      });
      expect(r.headers['Idempotency-Key'], isNotEmpty);
    });
  });

  group('/anmeld', () {
    testWidgets('a link that names nothing says so', (tester) async {
      await pumpRoutes(
        tester,
        FakeTheta((req, path) => null),
        routes: reportsRoutes,
        location: '/anmeld',
      );
      expect(
        find.text('Linket peger ikke på noget, der kan anmeldes.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a post with both routes: choose illegal, pick, send, receipt',
      (tester) async {
        final theta = FakeTheta((req, path) {
          if (path == '/posts/5') return ok(postWith(5));
          if (path == '/groups/2/rules') return ok([], page: pageInfo());
          if (path == '/posts/5/reports') {
            return ok({'id': 1, 'status': 'pending'});
          }
          return null;
        });
        await pumpRoutes(
          tester,
          theta,
          routes: reportsRoutes,
          location: '/anmeld?opslag=5&gruppe=2',
        );
        expect(find.text('Anmeld opslag'), findsOneWidget);
        expect(find.text('Hvad handler anmeldelsen om?'), findsOneWidget);
        // Nothing chosen: the send button waits.
        final send = find.widgetWithText(FilledButton, 'Send anmeldelse');
        expect(tester.widget<FilledButton>(send).onPressed, isNull);

        await tester.tap(find.text('Ulovligt indhold'));
        await tester.pumpAndSettle();
        expect(find.text('Hvilken slags ulovligt indhold?'), findsOneWidget);
        // The categories are a function message: tap the first radio.
        await tester.tap(find.byType(RadioListTile<String>).at(2));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Send anmeldelse'));
        await tester.pumpAndSettle();
        expect(FakeTheta.body(theta.last('/posts/5/reports', 'POST')), {
          'category': 'threats',
          'text': null,
        });
        expect(find.text('Tak for din anmeldelse'), findsOneWidget);
      },
    );

    testWidgets('a post only Theta may get: no choice, said so', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/posts/5') return ok(postWith(5, flag: false));
        if (path == '/posts/5/reports') {
          return apiError('conflict', 'Allerede', 409);
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/anmeld?kommentar=5',
      );
      expect(find.text('Anmeld kommentar'), findsOneWidget);
      expect(
        find.textContaining('Anmeldelsen går til Theta som ulovligt'),
        findsOneWidget,
      );
      expect(find.text('Hvad handler anmeldelsen om?'), findsNothing);
      await tester.tap(find.byType(RadioListTile<String>).at(5));
      await tester.pumpAndSettle();
      // "other" needs words.
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Send anmeldelse'),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField), 'Noget ulovligt');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send anmeldelse'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Du har allerede anmeldt det her til Theta. Teamet kigger på det.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a post that cannot be reported', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/posts/5') return apiError('notFound', 'Væk', 404);
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/anmeld?opslag=5',
      );
      expect(find.text('Det her kan du ikke anmelde.'), findsOneWidget);
    });

    testWidgets('rules route: flags with the chosen rule and leaves', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/posts/5') return ok(postWith(5, illegal: false));
        if (path == '/groups/2/rules') {
          return ok([
            {'id': 11, 'position': 1, 'title': 'Vær flink', 'body': null},
          ], page: pageInfo());
        }
        if (path == '/posts/5/flags') return ok({'id': 1});
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/anmeld?opslag=5&gruppe=2',
      );
      await tester.tap(find.byType(DropdownButtonFormField<int?>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1. Vær flink').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Grimt');
      await tester.tap(find.widgetWithText(FilledButton, 'Send anmeldelse'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/posts/5/flags', 'POST')), {
        'reason': 'Grimt',
        'ruleId': 11,
      });
      // Opened from its address alone: it leaves for the post.
      expect(find.text('pushed:/opslag/5'), findsOneWidget);
    });

    testWidgets('the group itself', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/groups/2') {
          return ok({'id': 2, 'slug': 'naboer', 'name': 'Naboerne'});
        }
        if (path == '/groups/2/reports') {
          return ok({'id': 1, 'status': 'pending'});
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/anmeld?gruppe=2',
      );
      expect(find.text('Anmeld gruppe'), findsOneWidget);
      await tester.tap(find.byType(RadioListTile<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send anmeldelse'));
      await tester.pumpAndSettle();
      expect(
        FakeTheta.body(theta.last('/groups/2/reports', 'POST'))['reason'],
        'spam',
      );
      expect(find.text('Tak for din anmeldelse'), findsOneWidget);
    });

    testWidgets('somebody in a conversation, with no shared group', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/conversations/4/report-targets') {
          return ok({
            'user': userJson(7, 'Ole'),
            'groups': [],
            'toStaff': true,
            'alreadyReported': false,
            'alreadyReportedIllegal': false,
            'can': {'report': true, 'reportIllegal': true},
          });
        }
        if (path == '/conversations/4/reports') {
          return ok({'blocked': true, 'declined': false});
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/anmeld?samtale=4&person=7&bloker=1',
      );
      expect(find.text('Anmeldelsen går til Theta'), findsOneWidget);
      // With no shared group the categories are the form.
      await tester.tap(find.byType(RadioListTile<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send anmeldelse'));
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/conversations/4/reports', 'POST')), {
        'userId': 7,
        'groupId': null,
        'category': 'threats',
        'block': true,
      });
      // Blocked: the inbox, not the conversation.
      expect(find.text('pushed:/beskeder'), findsOneWidget);
    });
  });

  group('/afgoerelser', () {
    testWidgets('a decision by the group, hidden: rule, note, way in', (
      tester,
    ) async {
      final theta = FakeTheta((req, path) {
        if (path == '/notifications/77') {
          return ok(
            decisionJson(
              params: {
                'removal': 'hidden',
                'rulePosition': 2,
                'ruleTitle': 'Ingen reklame',
                'reviewNote': 'Gentaget',
                'isComment': false,
              },
            ),
          );
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/afgoerelser/77',
      );
      expect(find.text('Det jeg skrev'), findsOneWidget);
      expect(find.text('Det, der blev fjernet'), findsOneWidget);
      expect(find.text('Se gruppens regler'), findsOneWidget);
      expect(
        find.textContaining(RegExp('Se (kommentaren|opslaget) i tråden')),
        findsOneWidget,
      );
    });

    testWidgets('not found', (tester) async {
      final theta = FakeTheta((req, path) => null);
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/afgoerelser/9',
      );
      expect(find.text('Afgørelsen kunne ikke findes'), findsOneWidget);
    });

    testWidgets('by Theta', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/notifications/77') {
          return ok(
            decisionJson(
              params: {
                'byTheta': true,
                'removal': 'deleted',
                'category': 'fraud',
              },
            ),
          );
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/afgoerelser/77',
      );
      expect(
        find.text(
          'Er det en fejl, så svar på mailen, du fik fra Theta. Vi fortæller aldrig, hvem der har anmeldt.',
        ),
        findsOneWidget,
      );
      expect(find.text('Se gruppens regler'), findsNothing);
    });
  });

  group('/feedback', () {
    testWidgets('writes, sends and thanks', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/feedback') return ok({'id': 1});
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/feedback',
      );
      expect(find.text('Giv feedback'), findsWidgets);
      final send = find.widgetWithText(FilledButton, 'Send feedback');
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      await tester.enterText(find.byType(TextField), 'Rigtig fin app');
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(FakeTheta.body(theta.last('/feedback', 'POST')), {
        'message': 'Rigtig fin app',
        'imageUploadIds': [],
      });
      expect(find.text('Tak for din feedback!'), findsOneWidget);
    });

    testWidgets('the server refusing says why', (tester) async {
      final theta = FakeTheta((req, path) {
        if (path == '/feedback') {
          return apiError('rateLimited', 'For mange', 429);
        }
        return null;
      });
      await pumpRoutes(
        tester,
        theta,
        routes: reportsRoutes,
        location: '/feedback',
      );
      await tester.enterText(find.byType(TextField), 'Hej hej');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send feedback'));
      await tester.pumpAndSettle();
      expect(
        find.text('For mange indsendelser. Vent et øjeblik og prøv igen.'),
        findsOneWidget,
      );
    });
  });
}
