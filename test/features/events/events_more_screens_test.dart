import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/features/events/widgets/event_card.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'event_fixtures.dart';

Map<String, dynamic> body(http.Request r) =>
    jsonDecode(r.body) as Map<String, dynamic>;

Map<String, dynamic> postJson(int id, String text) => {
  'id': id,
  'group': {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'},
  'author': user(2, 'Anna Andersen'),
  'isAnonymous': false,
  'title': null,
  'bodyHtml': '<p>$text</p>',
  'bodyBlocks': [
    {
      'type': 'paragraph',
      'content': [
        {'type': 'text', 'text': text},
      ],
    },
  ],
  'excerpt': text,
  'attachments': [],
  'polls': [],
  'createdAt': '2026-12-01T10:00:00.000Z',
  'replyCount': 0,
  'reactions': {'counts': []},
  'comments': [],
  'can': {'react': true, 'comment': true},
  'permalink': '/begivenheder/9#opslag-$id',
};

Future<void> window(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EventMap.showTiles = false;
  });

  testWidgets('discussion: posts are listed and a new one goes up', (
    tester,
  ) async {
    await window(tester, const Size(1200, 2400));
    final fake = FakeTheta({
      'GET /events/9': (r) => jsonResponse(envelope(eventJson(9))),
      'GET /events/9/posts': (r) => jsonResponse(
        envelope([postJson(1, 'Jeg tager kage med')], page: pageOf()),
      ),
      'POST /events/9/posts': (r) => jsonResponse(
        envelope(postJson(2, body(r)['bodyMarkdown'] as String)),
        201,
      ),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9/diskussion'));
    await tester.pumpAndSettle();
    expect(find.text('Jeg tager kage med'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Og jeg tager is');
    await tester.tap(find.widgetWithText(FilledButton, 'Slå op'));
    await tester.pumpAndSettle();
    final post = fake.calls('POST', '/events/9/posts').single;
    expect(body(post), {'bodyMarkdown': 'Og jeg tager is'});
    expect(post.headers['Idempotency-Key'], isNotEmpty);
    expect(find.text('Og jeg tager is'), findsOneWidget);
  });

  testWidgets('discussion closed to a non-participant', (tester) async {
    final fake = FakeTheta({
      'GET /events/9': (r) => jsonResponse(
        envelope(eventJson(9, can: {'readDiscussion': false, 'rsvp': true})),
      ),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9/diskussion'));
    await tester.pumpAndSettle();
    expect(find.text('Tilmeld dig for at deltage i snakken.'), findsOneWidget);
    expect(fake.calls('GET', '/events/9/posts'), isEmpty);
  });

  testWidgets('a post of the discussion opens in the post page', (
    tester,
  ) async {
    final fake = FakeTheta({
      'GET /events/9/posts/1': (r) =>
          jsonResponse(envelope(postJson(1, 'Jeg tager kage med'))),
      'GET /posts/1': (r) =>
          jsonResponse(envelope(postJson(1, 'Jeg tager kage med'))),
      'GET /posts/1/comments': (r) =>
          jsonResponse(envelope([], page: pageOf())),
      'POST /posts/read': (r) => jsonResponse(envelope(null)),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9/opslag/1'));
    await tester.pumpAndSettle();
    expect(fake.calls('GET', '/events/9/posts/1'), hasLength(1));
    expect(find.text('Jeg tager kage med'), findsWidgets);
  });

  testWidgets('a post that is not the event\'s says so', (tester) async {
    final fake = FakeTheta({
      'GET /events/9/posts/5': (r) => errorResponse(404, 'notFound'),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9/opslag/5'));
    await tester.pumpAndSettle();
    expect(
      find.text('Opslaget findes ikke — eller du har ikke adgang til det.'),
      findsOneWidget,
    );
  });

  testWidgets('sign-up page, signed out: the anonymous form', (tester) async {
    await window(tester, const Size(1000, 2400));
    final fake = FakeTheta({
      'GET /events/9': (r) => jsonResponse(
        envelope(
          eventJson(9, openSignup: true, isPubliclyVisible: true, capacity: 10),
        ),
      ),
      'POST /events/9/signups': (r) => jsonResponse(envelope(null), 202),
    });
    await tester.pumpWidget(
      eventsApp(fake, '/begivenheder/9/tilmeld', signedIn: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tilmeld dig'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Fornavn(e)'),
      'Ida',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Efternavn(e)'),
      'Holm',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'E-mail'),
      'ida@example.org',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Tilmeld'));
    await tester.pumpAndSettle();

    expect(body(fake.calls('POST', '/events/9/signups').single), {
      'email': 'ida@example.org',
      'firstName': 'Ida',
      'lastName': 'Holm',
      'joinGroup': false,
    });
    expect(find.text('Tjek din mail'), findsOneWidget);
    expect(find.text('Send igen'), findsOneWidget);
  }, skip: false);

  testWidgets('sign-up page, signed in: one button to sign up', (tester) async {
    await window(tester, const Size(1000, 2400));
    final fake = FakeTheta({
      'GET /events/9': (r) => jsonResponse(
        envelope(eventJson(9, openSignup: true, isPubliclyVisible: true)),
      ),
      'PUT /events/9/rsvp': (r) => jsonResponse(
        envelope({
          'rsvpSummary': {
            'goingCount': 3,
            'interestedCount': 1,
            'notGoingCount': 0,
          },
          'myRsvp': 'going',
        }),
      ),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9/tilmeld'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Tilmeld'));
    await tester.pumpAndSettle();
    expect(body(fake.calls('PUT', '/events/9/rsvp').single), {
      'status': 'going',
    });
  });

  testWidgets('organisers approve a request from the requests tab', (
    tester,
  ) async {
    await window(tester, const Size(1200, 2400));
    final fake = FakeTheta({
      'GET /events/9': (r) => jsonResponse(
        envelope({
          ...eventJson(
            9,
            inviteOnly: true,
            can: {'manageAttendance': true, 'edit': true},
          ),
          'pendingRequestCount': 1,
        }),
      ),
      'GET /events/9/attendance-requests': (r) => jsonResponse(
        envelope([
          {
            'user': user(5, 'Bo Bendsen'),
            'status': 'pending',
            'note': 'Jeg er nabo',
            'responseMessage': null,
            'createdAt': '2026-12-01T10:00:00.000Z',
            'decidedAt': null,
            'mitIdVerifiedAt': null,
            'thetaVerifiedAt': null,
            'memberSince': '2025-01-01T10:00:00.000Z',
            'sharedGroups': null,
            'can': {'message': false},
          },
        ], page: pageOf()),
      ),
      'POST /events/9/attendance-requests/decisions': (r) => jsonResponse(
        envelope({
          'approved': 1,
          'declined': 0,
          'rsvpSummary': {
            'goingCount': 3,
            'interestedCount': 0,
            'notGoingCount': 0,
          },
          'pendingRequestCount': 0,
        }),
      ),
    });
    await tester.pumpWidget(
      eventsApp(fake, '/begivenheder/9?fane=anmodninger'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bo Bendsen'), findsOneWidget);
    expect(find.text('Jeg er nabo'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Godkend'));
    await tester.pumpAndSettle();
    expect(
      body(
        fake.calls('POST', '/events/9/attendance-requests/decisions').single,
      ),
      {
        'userIds': [5],
        'decision': 'approve',
      },
    );
  });

  testWidgets('edit from the event page sends only what changed', (
    tester,
  ) async {
    await window(tester, const Size(1200, 2400));
    var title = 'Fællesspisning';
    final fake = FakeTheta({
      'GET /events/9': (r) => jsonResponse(
        envelope(eventJson(9, title: title, can: {'edit': true})),
      ),
      'GET /groups': (r) =>
          jsonResponse(envelope([groupJson(7, 'Naboerne')], page: pageOf())),
      'PATCH /events/9': (r) {
        title = body(r)['title'] as String;
        return jsonResponse(envelope(eventJson(9, title: title)));
      },
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Redigér begivenhed'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Navn *'),
      'Fællesspisning i gården',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Gem ændringer').first);
    await tester.pumpAndSettle();
    expect(body(fake.calls('PATCH', '/events/9').single), {
      'title': 'Fællesspisning i gården',
    });
    expect(find.text('Navn *'), findsNothing);
    expect(find.text('Fællesspisning i gården'), findsWidgets);
  });

  testWidgets('a phone: the events start in the top fifth of the screen', (
    tester,
  ) async {
    await window(tester, const Size(390, 844));
    final fake = FakeTheta({
      // Vejle, so "Nær dig" has its caption.
      'GET /users/1': (r) => jsonResponse(
        envelope({...user(1, 'Test Testesen'), 'baseLocation': 'kommune:0630'}),
      ),
      'GET /events': (r) => jsonResponse(
        envelope([
          for (final id in [9, 10])
            {
              ...eventJson(id),
              'point': {'lat': 55.70, 'lng': 9.53},
            },
        ], page: pageOf()),
      ),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Inden for 50 km'), findsOneWidget);
    final top = tester.getTopLeft(find.byType(EventCard).first).dy;
    expect(top, lessThan(844 * 0.2));
    expect(find.byTooltip('Kalendervisning'), findsOneWidget);
    expect(find.byTooltip('Opret begivenhed'), findsOneWidget);

    // Tidligere sits at the end of the filter row, scrolled to.
    await tester.ensureVisible(find.text('Tidligere'));
    await tester.tap(find.text('Tidligere'));
    await tester.pumpAndSettle();
    expect(
      fake.calls('GET', '/events').last.url.queryParameters['past'],
      'true',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow window: list, detail and form lay out', (tester) async {
    await window(tester, const Size(400, 900));
    final fake = FakeTheta({
      'GET /events': (r) => jsonResponse(
        envelope([
          eventJson(9, inviteOnly: true, isPubliclyVisible: true),
        ], page: pageOf()),
      ),
      'GET /events/9': (r) => jsonResponse(
        envelope(
          eventJson(9, can: {'edit': true, 'delete': true}, capacity: 20),
        ),
      ),
      'GET /groups': (r) =>
          jsonResponse(envelope([groupJson(7, 'Naboerne')], page: pageOf())),
    });
    await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kalendervisning'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(eventsApp(fake, '/begivenheder/opret'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
