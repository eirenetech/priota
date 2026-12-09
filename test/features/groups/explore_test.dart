import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/api/api_client.dart';
import 'package:priota/features/groups/explore_api.dart';
import 'package:priota/features/groups/explore_map.dart';
import 'package:priota/features/groups/groups_screen.dart';
import 'package:priota/features/groups/locations.dart';

import 'helpers.dart';

ApiClient _client(List<http.Request> log, Handler h) =>
    ApiClient(httpClient: fakeApi(log, h))..token = 'tok';

Map<String, dynamic> _pin(
  int id,
  String name, {
  double lat = 55.7,
  double lng = 12.5,
}) => {
  'id': id,
  'slug': 'g$id',
  'name': name,
  'imageUrl': null,
  'imageUrl2x': null,
  'cardImageUrl2x': null,
  'point': {'lat': lat, 'lng': lng},
};

void main() {
  setUp(() async {
    await setUpTestEnv();
    debugDisableMapTiles = true;
  });

  group('ExploreApi', () {
    test('near sends public only when asked, parses both lists', () async {
      final log = <http.Request>[];
      final api = _client(log, (req, path) {
        if (path == '/groups/near') {
          return ok({
            'origin': {
              'point': {'lat': 55.6, 'lng': 12.5},
              'approximate': true,
            },
            'near': [
              {'group': groupJson(name: 'Tæt på'), 'distanceM': 1234.0},
            ],
            'inYourArea': [groupJson(id: 8, slug: 'omr', name: 'Området')],
          });
        }
        return null;
      });
      final near = await api.fetchNearGroups(publicOnly: true);
      expect(log.single.url.queryParameters, {'public': 'true'});
      expect(near.approximate, isTrue);
      expect(near.near.single.group.name, 'Tæt på');
      expect(near.near.single.distanceM, 1234);
      expect(near.inYourArea.single.slug, 'omr');

      await api.fetchNearGroups();
      expect(log.last.url.queryParameters, isEmpty);
    });

    test('count sends q and public', () async {
      final log = <http.Request>[];
      final api = _client(log, (req, path) {
        if (path == '/group-count') {
          return ok({'total': 1236, 'withoutLocation': 4});
        }
        return null;
      });
      final c = await api.fetchGroupCount(q: 'strik', publicOnly: true);
      expect(log.single.url.queryParameters, {'q': 'strik', 'public': 'true'});
      expect(c.total, 1236);
      expect(c.withoutLocation, 4);
    });

    test(
      'places: every page, hasPoint=false, rows without place dropped',
      () async {
        final log = <http.Request>[];
        final api = _client(log, (req, path) {
          if (path == '/group-locations') {
            if (req.url.queryParameters['cursor'] == null) {
              return list([
                {'location': 'kommune:0101', 'groupCount': 3, 'group': null},
                {'location': null, 'groupCount': 1, 'group': null},
              ], next: 'c2');
            }
            return list([
              {
                'location': 'postnummer:4100',
                'groupCount': 1,
                'group': _pin(5, 'Ringsted'),
              },
            ]);
          }
          return null;
        });
        final places = await api.fetchGroupPlaces(q: 'a');
        expect(log.length, 2);
        expect(log.first.url.queryParameters['hasPoint'], 'false');
        expect(log.first.url.queryParameters['limit'], '100');
        expect(log.last.url.queryParameters['cursor'], 'c2');
        expect(places.map((p) => p.location), [
          'kommune:0101',
          'postnummer:4100',
        ]);
        expect(places.last.group?.name, 'Ringsted');
      },
    );

    test('pins: every page', () async {
      final log = <http.Request>[];
      final api = _client(log, (req, path) {
        if (path == '/group-points') {
          return req.url.queryParameters['cursor'] == null
              ? list([_pin(1, 'A')], next: 'n')
              : list([_pin(2, 'B')]);
        }
        return null;
      });
      final pins = await api.fetchGroupPins(publicOnly: true);
      expect(pins.map((p) => p.name), ['A', 'B']);
      expect(log.first.url.queryParameters['public'], 'true');
    });

    test('place search and area shape', () async {
      final log = <http.Request>[];
      final api = _client(log, (req, path) {
        if (path == '/places/search') {
          return ok([
            {
              'label': 'Rådhuspladsen 1, 1550 København V',
              'point': {'lat': 55.67, 'lng': 12.56},
            },
          ]);
        }
        if (Uri.decodeComponent(path) == '/places/areas/kommune:0101/shape') {
          return ok({
            'bbox': [
              [12.4, 55.6],
              [12.7, 55.8],
            ],
            'polygons': [
              [
                [
                  [12.4, 55.6],
                  [12.7, 55.6],
                  [12.7, 55.8],
                ],
              ],
            ],
          });
        }
        if (Uri.decodeComponent(path) == '/places/areas/kommune:0999/shape') {
          return apiError('notFound', 404);
        }
        return null;
      });
      final hits = await api.searchPlaces(' rådhus ');
      expect(log.last.url.queryParameters['q'], 'rådhus');
      expect(hits.single.point.lat, 55.67);
      final shape = await api.fetchAreaShape('kommune:0101');
      expect(shape!.polygons.single.length, 3);
      expect(shape.southWest!.lat, 55.6);
      expect(shape.northEast!.lng, 12.7);
      expect(await api.fetchAreaShape('kommune:0999'), isNull);
    });

    test('group order: PUT the whole list', () async {
      final log = <http.Request>[];
      final api = _client(log, (req, path) => null);
      await api.saveGroupOrder([3, 1, 2]);
      expect(log.single.method, 'PUT');
      expect(apiPath(log.single), '/me/group-order');
      expect(jsonDecode(log.single.body), {
        'groupIds': [3, 1, 2],
      });
    });
  });

  group('formatDistance', () {
    testWidgets('metres, km with comma, whole km, approximate', (tester) async {
      late BuildContext ctx;
      await pumpScreen(
        tester,
        Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
        client: fakeApi([], (_, _) => null),
      );
      expect(formatDistance(ctx, 340, false), '350 m');
      expect(formatDistance(ctx, 990, false), '1,0 km');
      expect(formatDistance(ctx, 1234, false), '1,2 km');
      expect(formatDistance(ctx, 12345, false), '12 km');
      expect(formatDistance(ctx, 1234, true), 'ca. 1,2 km');
    });
  });

  group('GroupsScreen', () {
    http.Response? handler(http.Request req, String path) {
      if (path == '/groups') {
        final q = req.url.queryParameters['q'];
        return list([
          groupJson(
            id: 1,
            slug: 'a',
            name: q == null ? 'Haveklubben' : 'Strikkeklubben',
          ),
          groupJson(id: 2, slug: 'b', name: 'Løbeholdet', status: 'active'),
        ]);
      }
      if (path == '/group-count') return ok({'total': 2, 'withoutLocation': 1});
      if (path == '/groups/near') {
        return ok({
          'origin': {
            'point': {'lat': 55.6, 'lng': 12.5},
            'approximate': false,
          },
          'near': [
            {'group': groupJson(name: 'Nabogruppen'), 'distanceM': 500.0},
          ],
          'inYourArea': [],
        });
      }
      return null;
    }

    testWidgets('renders cards; sort, search and public only reach the API', (
      tester,
    ) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupsScreen(),
        client: fakeApi(log, handler),
      );
      await settle(tester);
      expect(find.text('Udforsk grupper'), findsWidgets);
      expect(find.text('Haveklubben'), findsOneWidget);
      expect(find.text('Løbeholdet'), findsOneWidget);
      final first = log.firstWhere((r) => apiPath(r) == '/groups');
      expect(first.url.queryParameters['sort'], 'recommended');
      expect(log.any((r) => apiPath(r) == '/group-count'), isTrue);

      // Sort.
      await tester.tap(find.text('Anbefalet'));
      await settle(tester, 12);
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Største'),
      );
      await settle(tester);
      expect(
        log
            .lastWhere((r) => apiPath(r) == '/groups')
            .url
            .queryParameters['sort'],
        'largest',
      );

      // Search (debounced).
      await tester.enterText(find.byType(TextField), 'strik');
      await tester.pump(const Duration(milliseconds: 300));
      await settle(tester);
      final searched = log.lastWhere((r) => apiPath(r) == '/groups');
      expect(searched.url.queryParameters['q'], 'strik');
      expect(searched.url.queryParameters['sort'], 'largest');
      expect(find.text('Strikkeklubben'), findsOneWidget);
      expect(
        log
            .lastWhere((r) => apiPath(r) == '/group-count')
            .url
            .queryParameters['q'],
        'strik',
      );

      // Public only.
      await tester.tap(find.text('Kun offentlige grupper'));
      await settle(tester);
      expect(
        log
            .lastWhere((r) => apiPath(r) == '/groups')
            .url
            .queryParameters['public'],
        'true',
      );
      expect(
        log
            .lastWhere((r) => apiPath(r) == '/group-count')
            .url
            .queryParameters['public'],
        'true',
      );
    });

    testWidgets('empty list says no groups found', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupsScreen(),
        client: fakeApi(log, (req, path) => null),
      );
      await settle(tester);
      expect(find.text('Ingen grupper fundet'), findsOneWidget);
    });

    testWidgets('Nærmest asks /groups/near and shows distance', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupsScreen(),
        client: fakeApi(log, handler),
      );
      await settle(tester);
      await tester.tap(find.text('Anbefalet'));
      await settle(tester, 12);
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Nærmest'),
      );
      await settle(tester);
      expect(log.any((r) => apiPath(r) == '/groups/near'), isTrue);
      expect(find.text('Nær dig'), findsOneWidget);
      expect(find.text('Nabogruppen'), findsOneWidget);
      expect(find.text('500 m'), findsOneWidget);
    });

    testWidgets('Nærmest without an area asks for one', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupsScreen(),
        client: fakeApi(log, (req, path) {
          if (path == '/groups/near') {
            return ok({'origin': null, 'near': [], 'inYourArea': []});
          }
          return null;
        }),
      );
      await settle(tester);
      await tester.tap(find.text('Anbefalet'));
      await settle(tester, 12);
      await tester.tap(
        find.widgetWithText(CheckedPopupMenuItem<String>, 'Nærmest'),
      );
      await settle(tester);
      expect(
        find.text('Vælg dit område på din profil for at se grupper nær dig'),
        findsOneWidget,
      );
      expect(find.text('Ingen grupper fundet'), findsNothing);
      await tester.tap(find.text('Vælg område'));
      await settle(tester);
      expect(find.text('pushed:/profil/1?rediger=1'), findsOneWidget);
    });

    testWidgets('map view loads places and pins', (tester) async {
      final log = <http.Request>[];
      await pumpScreen(
        tester,
        const GroupsScreen(),
        client: fakeApi(log, (req, path) {
          if (path == '/group-locations') {
            return list([
              {'location': 'kommune:0101', 'groupCount': 3, 'group': null},
            ]);
          }
          if (path == '/group-points') {
            return list([_pin(1, 'Pinnen', lat: 57.05, lng: 9.92)]);
          }
          return handler(req, path);
        }),
      );
      await settle(tester);
      await tester.tap(find.text('Kort'));
      await settle(tester);
      final places = log.firstWhere((r) => apiPath(r) == '/group-locations');
      expect(places.url.queryParameters['hasPoint'], 'false');
      expect(log.any((r) => apiPath(r) == '/group-points'), isTrue);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('a 400 px window lays out without overflow', (tester) async {
      await pumpScreen(
        tester,
        const GroupsScreen(),
        client: fakeApi([], handler),
        size: const Size(400, 800),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Haveklubben'), findsOneWidget);
    });
  });
}
