// "Nær dig" among events: distances from the profile's area, the list's
// filters (Nær dig, Mine grupper, Jeg deltager, Hele landet) and the feed's
// pick. The reader lives in Vejle Kommune and is in Naboerne (id 7).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:priota/features/events/nearby.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:priota/features/feed/feed_api.dart';
import 'package:priota/features/groups/locations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'event_fixtures.dart';

const vejle = {'lat': 55.71, 'lng': 9.53};
const kolding = {'lat': 55.49, 'lng': 9.47};
const copenhagen = {'lat': 55.676, 'lng': 12.568};

const otherGroup = {'id': 50, 'slug': 'andre', 'name': 'Andre'};

Map<String, dynamic> event(
  int id,
  String title, {
  Map<String, dynamic>? point,
  bool mine = false,
}) => {
  ...eventJson(id, title: title, point: point),
  'groups': [
    mine ? {'id': 7, 'slug': 'naboer', 'name': 'Naboerne'} : otherGroup,
  ],
};

final everywhere = [
  event(21, 'Loppemarked i Vejle', point: vejle),
  event(22, 'Koncert i Kolding', point: kolding),
  event(23, 'Foredrag i København', point: copenhagen),
  event(24, 'Naboernes tur til København', point: copenhagen, mine: true),
  event(25, 'Online møde'),
];

FakeTheta theta({String? area = 'kommune:0630', List<Object>? events}) =>
    FakeTheta({
      'GET /users/1': (r) => jsonResponse(
        envelope({...user(1, 'Test Testesen'), 'baseLocation': area}),
      ),
      'GET /groups': (r) =>
          jsonResponse(envelope([groupJson(7, 'Naboerne')], page: pageOf())),
      'GET /events': (r) =>
          jsonResponse(envelope(events ?? everywhere, page: pageOf())),
    });

Future<void> bigWindow(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

GroupEventItem item(
  int id, {
  Map<String, double>? point,
  Set<int> groups = const {50},
  String? rsvp,
}) => GroupEventItem(
  raw: const {},
  id: id,
  title: '$id',
  lat: point?['lat'],
  lng: point?['lng'],
  groupIds: groups,
  myRsvp: rsvp,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EventMap.showTiles = false;
  });

  group('measuring', () {
    test('Vejle to Copenhagen is about 200 km, to Kolding about 25', () {
      final place = EventsPlace(area: lookupLocation('kommune:0630'));
      final cph = place.kmTo(copenhagen['lat'], copenhagen['lng'])!;
      final kol = place.kmTo(kolding['lat'], kolding['lng'])!;
      expect(cph, inInclusiveRange(190, 210));
      expect(kol, inInclusiveRange(20, 30));
      expect(place.isNear({50}, kolding['lat'], kolding['lng']), isTrue);
      expect(place.isNear({50}, copenhagen['lat'], copenhagen['lng']), isFalse);
      expect(place.isNear({50}, null, null), isFalse);
    });

    test('the reader\'s groups are near wherever they are', () {
      final place = EventsPlace(
        area: lookupLocation('kommune:0630'),
        myGroupIds: const {7},
      );
      expect(place.isNear({7}, copenhagen['lat'], copenhagen['lng']), isTrue);
      expect(place.isNear({7}, null, null), isTrue);
    });

    test('no area, or the whole country, measures nothing', () {
      expect(EventsPlace.none.hasOrigin, isFalse);
      final land = EventsPlace(area: lookupLocation('land:dk'));
      expect(land.hasOrigin, isFalse);
      expect(land.kmTo(55.7, 9.5), isNull);
    });
  });

  group('the feed\'s pick', () {
    final place = EventsPlace(
      area: lookupLocation('kommune:0630'),
      myGroupIds: const {7},
    );

    test('going first, then the reader\'s groups, then near; far is out', () {
      final events = [
        item(1, point: copenhagen),
        item(2, point: kolding),
        item(3, groups: {7}),
        item(4, point: copenhagen, rsvp: 'going'),
        item(5, point: vejle),
      ];
      expect(pickFeedEvents(events, place).map((e) => e.id), [4, 3, 2, 5]);
    });

    test('without an area the rest follows in Theta\'s order', () {
      const noArea = EventsPlace(myGroupIds: {7});
      final events = [
        item(1, point: copenhagen),
        item(2, groups: {7}),
        item(3, point: kolding),
      ];
      expect(pickFeedEvents(events, noArea).map((e) => e.id), [2, 1, 3]);
    });

    test('reads the pin, the groups and the answer from the wire', () {
      final e = GroupEventItem.fromJson({
        ...event(24, 'Tur', point: copenhagen, mine: true),
        'myRsvp': 'interested',
        'hostGroup': {'id': 9, 'slug': 'v', 'name': 'Vært'},
      });
      expect(e.lat, copenhagen['lat']);
      expect(e.groupIds, {7, 9});
      expect(e.myRsvp, 'interested');
    });
  });

  group('/begivenheder', () {
    testWidgets('"Nær dig" keeps Vejle, Kolding and the reader\'s groups', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = theta();
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();

      expect(
        find.text('Inden for 50 km af Vejle Kommune, og alt i dine grupper.'),
        findsOneWidget,
      );
      expect(find.text('Loppemarked i Vejle'), findsOneWidget);
      expect(find.text('Koncert i Kolding'), findsOneWidget);
      expect(find.text('Naboernes tur til København'), findsOneWidget);
      expect(find.text('Foredrag i København'), findsNothing);
      expect(find.text('Online møde'), findsNothing);
      // Every shown event has a pin, so a distance from the area's centre.
      expect(
        find.textContaining(RegExp(r'^Folkets Hus · ca\. \d+ km$')),
        findsNWidgets(3),
      );
      expect(find.text('Folkets Hus · ca. 24 km'), findsOneWidget);
      // Filtered here, so it reads big pages.
      expect(
        fake.calls('GET', '/events').last.url.queryParameters['limit'],
        '100',
      );

      await tester.tap(find.text('Hele landet'));
      await tester.pumpAndSettle();
      expect(find.text('Foredrag i København'), findsOneWidget);
      expect(find.text('Online møde'), findsOneWidget);
      expect(
        fake.calls('GET', '/events').last.url.queryParameters['limit'],
        isNull,
      );

      await tester.tap(find.text('Mine grupper'));
      await tester.pumpAndSettle();
      expect(find.text('Naboernes tur til København'), findsOneWidget);
      expect(find.text('Loppemarked i Vejle'), findsNothing);

      await tester.tap(find.text('Jeg deltager'));
      await tester.pumpAndSettle();
      expect(
        fake.calls('GET', '/events').last.url.queryParameters['attending'],
        'me',
      );
    });

    testWidgets('nothing near: says so and offers the whole country', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = theta(
        events: [event(23, 'Foredrag i København', point: copenhagen)],
      );
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();
      expect(
        find.text('Ingen begivenheder inden for 50 km af dit område.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Se hele landet'));
      await tester.pumpAndSettle();
      expect(find.text('Foredrag i København'), findsOneWidget);
    });

    testWidgets('a filtered list reads on until it has enough', (tester) async {
      await bigWindow(tester);
      var page = 0;
      final fake = FakeTheta({
        'GET /users/1': (r) => jsonResponse(
          envelope({...user(1, 'T'), 'baseLocation': 'kommune:0630'}),
        ),
        'GET /events': (r) {
          page++;
          // Two pages of far events, then one near, then the end.
          final items = page < 3
              ? [event(100 + page, 'Langt væk $page', point: copenhagen)]
              : [event(200, 'Tæt på', point: vejle)];
          return jsonResponse(
            envelope(items, page: pageOf(next: page < 3 ? 'c$page' : null)),
          );
        },
      });
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();
      expect(find.text('Tæt på'), findsOneWidget);
      expect(find.textContaining('Langt væk'), findsNothing);
      expect(fake.calls('GET', '/events'), hasLength(3));
      expect(
        fake.calls('GET', '/events')[1].url.queryParameters['cursor'],
        'c1',
      );
    });

    testWidgets('without an area: a prompt, and the whole country', (
      tester,
    ) async {
      await bigWindow(tester);
      final fake = theta(area: null);
      await tester.pumpWidget(eventsApp(fake, '/begivenheder'));
      await tester.pumpAndSettle();
      expect(
        find.text('Du ser hele landet, indtil du vælger dit område.'),
        findsOneWidget,
      );
      expect(find.text('Foredrag i København'), findsOneWidget);
      expect(find.text('Online møde'), findsOneWidget);
      // No area, no distances.
      expect(find.textContaining('km'), findsNothing);
      await tester.tap(find.text('Vælg område'));
      await tester.pumpAndSettle();
      expect(find.text('PROFILE'), findsOneWidget);
    });

    testWidgets('signed out: no filters, Theta\'s list', (tester) async {
      await bigWindow(tester);
      final fake = theta();
      await tester.pumpWidget(
        eventsApp(fake, '/begivenheder', signedIn: false),
      );
      await tester.pumpAndSettle();
      expect(find.text('Nær dig'), findsNothing);
      expect(find.text('Foredrag i København'), findsOneWidget);
      expect(fake.calls('GET', '/users/1'), isEmpty);
    });
  });

  test('a partial read is not kept', () async {
    var groupsCalls = 0;
    final fake = FakeTheta({
      'GET /users/1': (r) => errorResponse(500, 'internal'),
      'GET /groups': (r) {
        groupsCalls++;
        return jsonResponse(envelope([], page: pageOf()));
      },
    });
    final api = fake.api();
    final first = await loadEventsPlace(api, 1);
    expect(first.hasOrigin, isFalse);
    await loadEventsPlace(api, 1);
    expect(groupsCalls, 2);
  });

  test('a whole read is kept until forgotten', () async {
    final fake = theta();
    final api = fake.api();
    final place = await loadEventsPlace(api, 1);
    expect(place.hasOrigin, isTrue);
    expect(place.myGroupIds, {7});
    await loadEventsPlace(api, 1);
    expect(fake.calls('GET', '/users/1'), hasLength(1));
    forgetEventsPlace(api);
    await loadEventsPlace(api, 1);
    expect(fake.calls('GET', '/users/1'), hasLength(2));
  });

  test('signed out reads nothing', () async {
    final fake = theta();
    expect(await loadEventsPlace(fake.api(), null), EventsPlace.none);
    expect(fake.log, isEmpty);
  });
}
