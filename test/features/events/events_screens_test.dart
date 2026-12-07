import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'event_fixtures.dart';

Map<String, dynamic> body(http.Request r) =>
    jsonDecode(r.body) as Map<String, dynamic>;

Future<void> bigWindow(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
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

  group('/begivenheder', () {
    testWidgets('lists events, switches to past and shows its empty state', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = FakeTheta({
        'GET /events': (r) => r.url.queryParameters['past'] == 'true'
            ? jsonResponse(envelope([], page: pageOf()))
            : jsonResponse(
                envelope([
                  eventJson(9, title: 'Fællesspisning'),
                  eventJson(10, title: 'Loppemarked', isPubliclyVisible: true),
                ], page: pageOf()),
              ),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();

      expect(find.text('Udforsk begivenheder'), findsOneWidget);
      expect(find.text('Fællesspisning'), findsOneWidget);
      expect(find.text('Loppemarked'), findsOneWidget);
      expect(find.text('OFFENTLIG'), findsOneWidget);
      expect(find.text('Naboerne'), findsNWidgets(2));
      expect(find.text('Opret begivenhed'), findsOneWidget);

      await tester.tap(find.text('Tidligere'));
      await tester.pumpAndSettle();
      expect(fake.log.last.url.queryParameters['past'], 'true');
      expect(
        find.textContaining('Ingen tidligere begivenheder'),
        findsOneWidget,
      );
    });

    testWidgets('the calendar asks for the whole month', (tester) async {
      await bigWindow(tester);
      final now = DateTime.now();
      final inMonth = DateTime(now.year, now.month, 15, 17).toUtc();
      final fake = FakeTheta({
        'GET /events': (r) => jsonResponse(
          envelope([
            eventJson(
              9,
              title: 'Månedsmøde',
              startsAt: inMonth.toIso8601String(),
            ),
          ], page: pageOf()),
        ),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kalendervisning'));
      await tester.pumpAndSettle();

      final q = fake.log.last.url.queryParameters;
      expect(q['limit'], '100');
      expect(
        q['from'],
        DateTime(now.year, now.month).toUtc().toIso8601String(),
      );
      expect(
        q['to'],
        DateTime(now.year, now.month + 1).toUtc().toIso8601String(),
      );
      // The title in its day (wide window), and the day's list on a tap.
      expect(find.text('Månedsmøde'), findsOneWidget);
      await tester.tap(find.text('15'));
      await tester.pumpAndSettle();
      expect(find.text('Månedsmøde'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Næste måned'));
      await tester.pumpAndSettle();
      expect(find.text('I dag'), findsOneWidget);
    });

    testWidgets('an error offers to try again', (tester) async {
      final fake = FakeTheta({
        'GET /events': (r) =>
            errorResponse(503, 'unavailable', 'Theta er nede'),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();
      expect(find.text('Theta er nede'), findsOneWidget);
      expect(find.text('Prøv igen'), findsOneWidget);
    });

    testWidgets('?opret=1 leads to the create page', (tester) async {
      final fake = FakeTheta({});
      await tester.pumpWidget(eventsApp(fake, '/begivenheder?opret=1'));
      await tester.pumpAndSettle();
      expect(find.text('Opret begivenhed'), findsWidgets);
      expect(find.text('Navn *'), findsOneWidget);
    });
  });

  group('/begivenheder/[id]', () {
    testWidgets('RSVP: going, then the server state is shown', (tester) async {
      await bigWindow(tester);
      String? mine;
      final fake = FakeTheta({
        'GET /events/9': (r) => jsonResponse(
          envelope(eventJson(9, myRsvp: mine, going: mine == 'going' ? 3 : 2)),
        ),
        'PUT /events/9/rsvp': (r) {
          mine = body(r)['status'] as String;
          return jsonResponse(
            envelope({
              'rsvpSummary': {
                'goingCount': 3,
                'interestedCount': 1,
                'notGoingCount': 0,
              },
              'myRsvp': mine,
            }),
          );
        },
        'GET /events/9/rsvps': (r) => jsonResponse(
          envelope([
            {
              'user': user(5, 'Bo Bendsen'),
              'status': 'going',
              'createdAt': '2026-12-01T10:00:00.000Z',
            },
          ], page: pageOf()),
        ),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
      await tester.pumpAndSettle();

      expect(find.text('Fællesspisning'), findsWidgets);
      expect(find.text('Vi spiser sammen.'), findsOneWidget);
      expect(find.text('Folkets Hus'), findsOneWidget);
      expect(find.text('Bo Bendsen'), findsOneWidget);
      expect(
        fake
            .calls('GET', '/events/9/rsvps')
            .first
            .url
            .queryParameters['status'],
        'going',
      );

      await tester.tap(find.text('Tilmeld / Interesseret'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Deltager').last);
      await tester.pumpAndSettle();

      final put = fake.calls('PUT', '/events/9/rsvp').single;
      expect(body(put), {'status': 'going'});
      final button = find.byKey(const ValueKey('rsvp-button'));
      expect(find.text('Tilmeld / Interesseret'), findsNothing);
      expect(
        find.descendant(of: button, matching: find.text('Deltager')),
        findsOneWidget,
      );

      // Picking the same answer again withdraws it.
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text('(fjern)'), findsOneWidget);
    });

    testWidgets('a full event: "Deltager" is disabled, a refusal is said', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = FakeTheta({
        'GET /events/9': (r) => jsonResponse(
          envelope(
            eventJson(9, capacity: 2, going: 2, can: {'rsvpGoing': false}),
          ),
        ),
        'PUT /events/9/rsvp': (r) => errorResponse(409, 'eventAtCapacity'),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tilmeld / Interesseret'));
      await tester.pumpAndSettle();
      expect(find.text('(fuldt booket)'), findsOneWidget);
      final going = tester.widget<MenuItemButton>(
        find.widgetWithText(MenuItemButton, 'Deltager'),
      );
      expect(going.onPressed, isNull);

      await tester.tap(find.widgetWithText(MenuItemButton, 'Interesseret'));
      await tester.pumpAndSettle();
      expect(find.text('Begivenheden er fuldt booket.'), findsOneWidget);
    });

    testWidgets('invite-only: ask to attend with a note', (tester) async {
      await bigWindow(tester);
      var asked = false;
      final fake = FakeTheta({
        'GET /events/9': (r) => jsonResponse(
          envelope(
            eventJson(
              9,
              inviteOnly: true,
              can: {'rsvp': false, 'requestAttendance': !asked},
              myAttendanceRequest: asked
                  ? {
                      'status': 'pending',
                      'note': 'Jeg bor på vejen',
                      'responseMessage': null,
                      'createdAt': '2026-12-01T10:00:00.000Z',
                      'decidedAt': null,
                    }
                  : null,
            ),
          ),
        ),
        'PUT /events/9/attendance-request': (r) {
          asked = true;
          return jsonResponse(
            envelope({
              'myAttendanceRequest': {
                'status': 'pending',
                'note': 'Jeg bor på vejen',
              },
              'rsvpSummary': {
                'goingCount': 2,
                'interestedCount': 0,
                'notGoingCount': 0,
              },
              'myRsvp': null,
            }),
          );
        },
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
      await tester.pumpAndSettle();

      expect(find.text('Efter invitation'), findsWidgets);
      await tester.tap(
        find.widgetWithText(FilledButton, 'Anmod om at deltage'),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Jeg bor på vejen');
      await tester.tap(find.text('Send anmodning'));
      await tester.pumpAndSettle();

      expect(body(fake.calls('PUT', '/events/9/attendance-request').single), {
        'note': 'Jeg bor på vejen',
      });
      expect(
        find.text('Din anmodning afventer arrangørernes svar'),
        findsOneWidget,
      );
      expect(find.text('Træk anmodning tilbage'), findsOneWidget);
    });

    testWidgets('not a member: join to RSVP', (tester) async {
      await bigWindow(tester);
      final fake = FakeTheta({
        'GET /events/9': (r) =>
            jsonResponse(envelope(eventJson(9, can: {'rsvp': false}))),
        'GET /groups/naboer': (r) => jsonResponse(
          envelope({
            ...groupJson(7, 'Naboerne'),
            'slug': 'naboer',
            'viewerMembership': null,
            'can': {'join': true},
          }),
        ),
        'PUT /groups/naboer/membership': (r) =>
            jsonResponse(envelope({'status': 'active'}), 201),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bliv medlem for at tilmelde dig'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Bliv medlem'));
      await tester.pumpAndSettle();
      expect(fake.calls('PUT', '/groups/naboer/membership'), hasLength(1));
      // The event is read again once a member.
      expect(fake.calls('GET', '/events/9').length, greaterThanOrEqualTo(2));
    });

    testWidgets('a 404 with no groups to name says "not found"', (
      tester,
    ) async {
      final fake = FakeTheta({
        'GET /events/9': (r) => errorResponse(404, 'notFound'),
        'GET /events/9/host-groups': (r) => jsonResponse(envelope([])),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
      await tester.pumpAndSettle();
      expect(find.text('Begivenheden blev ikke fundet.'), findsOneWidget);
    });

    testWidgets('organisers: delete asks first, then goes back to the list', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = FakeTheta({
        'GET /events/9': (r) => jsonResponse(
          envelope(eventJson(9, can: {'edit': true, 'delete': true})),
        ),
        'DELETE /events/9': (r) => jsonResponse(null, 204),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/9'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Slet').last);
      await tester.pumpAndSettle();
      expect(find.text('Slet begivenhed?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Slet'));
      await tester.pumpAndSettle();
      expect(fake.calls('DELETE', '/events/9'), hasLength(1));
      expect(find.text('Udforsk begivenheder'), findsOneWidget);
    });
  });

  group('/begivenheder/opret', () {
    testWidgets('names what is missing, then creates in the only group', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = FakeTheta({
        'GET /groups': (r) =>
            jsonResponse(envelope([groupJson(7, 'Naboerne')], page: pageOf())),
        'POST /events': (r) =>
            jsonResponse(envelope(eventJson(10, title: 'Sommerfest')), 201),
        'GET /events/10': (r) =>
            jsonResponse(envelope(eventJson(10, title: 'Sommerfest'))),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/opret'));
      await tester.pumpAndSettle();

      // The only group is the organizer.
      expect(find.text('Naboerne'), findsWidgets);

      await tester.tap(find.widgetWithText(FilledButton, 'Opret'));
      await tester.pumpAndSettle();
      expect(find.text('Skriv et navn.'), findsOneWidget);
      expect(find.text('Vælg hvornår begivenheden starter.'), findsWidgets);
      expect(fake.calls('POST', '/events'), isEmpty);

      await tester.enterText(
        find.widgetWithText(TextField, 'Navn *'),
        'Sommerfest',
      );
      await tester.tap(find.text('Vælg dato').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vælg tidspunkt').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Opret'));
      await tester.pumpAndSettle();
      if (fake.calls('POST', '/events').isEmpty) {
        // Today at 17.00 may be past: the soft gate stops once.
        expect(find.text('Starttidspunktet ligger i fortiden.'), findsWidgets);
        await tester.tap(find.widgetWithText(FilledButton, 'Opret'));
        await tester.pumpAndSettle();
      }

      final post = fake.calls('POST', '/events').single;
      expect(post.headers['Idempotency-Key'], isNotEmpty);
      final sent = body(post);
      expect(sent['title'], 'Sommerfest');
      expect(sent['groupIds'], [7]);
      expect(sent['inviteOnly'], false);
      final start = DateTime.parse(sent['startsAt'] as String).toLocal();
      final today = DateTime.now();
      expect(
        [start.year, start.month, start.day, start.hour, start.minute],
        [today.year, today.month, today.day, 17, 0],
      );
      // A public group's event is public by default, but not flagged so.
      expect(sent['isPrivate'], false);
      expect(sent['isPublic'], false);
      expect(sent.containsKey('groupless'), isFalse);

      // The new event's page replaces the form.
      expect(find.text('Sommerfest'), findsWidgets);
      expect(find.text('Navn *'), findsNothing);
    });

    testWidgets('in no group, the event is personal (groupless)', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = FakeTheta({
        'GET /groups': (r) => jsonResponse(envelope([], page: pageOf())),
        'POST /events': (r) =>
            jsonResponse(envelope(eventJson(11, groupless: true)), 201),
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder/opret'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Navn *'), 'Grill');
      await tester.tap(find.text('Vælg dato').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vælg tidspunkt').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 2 && fake.calls('POST', '/events').isEmpty; i++) {
        await tester.tap(find.widgetWithText(FilledButton, 'Opret'));
        await tester.pumpAndSettle();
      }
      final sent = body(fake.calls('POST', '/events').single);
      expect(sent['groupless'], true);
      expect(sent['listed'], false);
      expect(sent.containsKey('groupIds'), isFalse);
      expect(sent.containsKey('isPublic'), isFalse);
    });
  });
}
