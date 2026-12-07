import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:priota/features/groups/explore_map.dart';
import 'package:priota/features/groups/map_pages.dart';
import 'package:priota/features/groups/models.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await setUpTestEnv();
    debugDisableMapTiles = true;
  });

  testWidgets('pin picker: pin from the URL, Brug returns it', (tester) async {
    final log = <http.Request>[];
    Map<String, Object?>? result;
    await pumpScreen(
      tester,
      PinPickerScreen(
        query: const {'lat': '55.67', 'lng': '12.56'},
        onDone: (r) => result = r,
      ),
      client: fakeApi(log, (req, path) => null),
    );
    await settle(tester);
    expect(find.text('Nålen er sat'), findsOneWidget);
    await tester.tap(find.text('Brug'));
    await tester.pump();
    expect(result, {
      'point': {'lat': 55.67, 'lng': 12.56},
      'address': null,
      'token': null,
    });
  });

  testWidgets('pin picker: removing returns point null', (tester) async {
    Map<String, Object?>? result;
    await pumpScreen(
      tester,
      PinPickerScreen(
        query: const {'lat': '55.67', 'lng': '12.56'},
        onDone: (r) => result = r,
      ),
      client: fakeApi([], (req, path) => null),
    );
    await settle(tester);
    await tester.tap(find.text('Fjern nålen'));
    await tester.pump();
    await tester.tap(find.text('Brug'));
    await tester.pump();
    expect(result!['point'], isNull);
  });

  testWidgets('pin picker: address search picks a hit', (tester) async {
    final log = <http.Request>[];
    Map<String, Object?>? result;
    await pumpScreen(
      tester,
      PinPickerScreen(onDone: (r) => result = r),
      client: fakeApi(log, (req, path) {
        if (path == '/places/search') {
          return ok([
            {
              'label': 'Rådhuspladsen 1',
              'point': {'lat': 55.676, 'lng': 12.568},
            },
          ]);
        }
        return null;
      }),
    );
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'rådhus');
    await tester.pump(const Duration(milliseconds: 300));
    await settle(tester);
    expect(
      log.lastWhere((r) => apiPath(r) == '/places/search').url.queryParameters,
      {'q': 'rådhus'},
    );
    await tester.tap(find.text('Rådhuspladsen 1'));
    await settle(tester);
    await tester.tap(find.text('Brug'));
    await tester.pump();
    expect(result, {
      'point': {'lat': 55.676, 'lng': 12.568},
      'address': 'Rådhuspladsen 1',
      'token': null,
    });
  });

  testWidgets('pin picker group mode: area token kept, invalid one ignored', (
    tester,
  ) async {
    Map<String, Object?>? result;
    await pumpScreen(
      tester,
      PinPickerScreen(
        query: const {'mode': 'group', 'token': 'kommune:0751'},
        onDone: (r) => result = r,
      ),
      client: fakeApi([], (req, path) => null),
    );
    await settle(tester);
    await tester.tap(find.text('Brug'));
    await tester.pump();
    expect(result!['token'], 'kommune:0751');

    await pumpScreen(
      tester,
      PinPickerScreen(
        query: const {'mode': 'group', 'token': 'drop table'},
        onDone: (r) => result = r,
      ),
      client: fakeApi([], (req, path) => null),
    );
    await settle(tester);
    await tester.tap(find.text('Brug'));
    await tester.pump();
    expect(result!['token'], isNull);
  });

  testWidgets('map point: a map for valid coordinates, nothing otherwise', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const MapPointScreen(query: {'lat': '55.67', 'lng': '12.56'}),
      client: fakeApi([], (req, path) => null),
    );
    await settle(tester);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.text('Vis rute'), findsOneWidget);

    await pumpScreen(
      tester,
      const MapPointScreen(query: {'lat': '95', 'lng': '12.56'}),
      client: fakeApi([], (req, path) => null),
    );
    await settle(tester);
    expect(find.byType(FlutterMap), findsNothing);
  });

  test('directions URL', () {
    expect(
      MapPointScreen.directionsUrl(const GeoPoint(55.5, 12.25)),
      'https://www.openstreetmap.org/directions?to=55.5%2C12.25',
    );
  });

  testWidgets('pin picker on an unmarked map has no pin text', (tester) async {
    await pumpScreen(
      tester,
      const PinPickerScreen(),
      client: fakeApi([], (req, path) => null),
    );
    await settle(tester);
    expect(find.text('Nålen er sat'), findsNothing);
    expect(find.byType(MarkerLayer), findsNothing);
    expect(find.byType(Scaffold), findsWidgets);
  });
}
