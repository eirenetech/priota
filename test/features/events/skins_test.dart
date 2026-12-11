// Events in the studio skins: the list as panels with date chips, the event
// page opening with the skin's hero, at phone and desktop widths.

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/theme/skin_widgets.dart';

import 'event_fixtures.dart';

FakeTheta _fake() => FakeTheta({
  'GET /events': (r) => jsonResponse(
    envelope([
      eventJson(9),
      eventJson(10, title: 'Søndagstur i skoven', isPubliclyVisible: true),
    ], page: pageOf()),
  ),
  'GET /events/9': (r) => jsonResponse(envelope(eventJson(9))),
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

Future<void> _size(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(() => initializeDateFormatting('da'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final skin in [Skins.futuristic, Skins.cartoon]) {
    for (final width in [400.0, 1280.0]) {
      testWidgets('${skin.id} at $width: list with date chips', (tester) async {
        await _size(tester, width);
        await tester.pumpWidget(
          eventsApp(_fake(), '/begivenheder', skin: skin),
        );
        await tester.pumpAndSettle();
        // A phone: the title in the app bar instead of the big heading.
        expect(
          find.byType(SkinPageHeading),
          width < 600 ? findsNothing : findsOneWidget,
        );
        if (width < 600) expect(find.text('Begivenheder'), findsOneWidget);
        expect(find.byType(SkinDateChip), findsNWidgets(2));
        expect(find.text('Søndagstur i skoven'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('${skin.id} at $width: the event page with its hero', (
        tester,
      ) async {
        await _size(tester, width);
        await tester.pumpWidget(
          eventsApp(_fake(), '/begivenheder/9', skin: skin),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SkinHero), findsOneWidget);
        expect(find.text('Fællesspisning'), findsWidgets);
        expect(find.text('Vi spiser sammen.'), findsOneWidget);
        expect(find.byType(SkinPanel), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Klassisk keeps its cards', (tester) async {
    await _size(tester, 1280);
    await tester.pumpWidget(eventsApp(_fake(), '/begivenheder/9'));
    await tester.pumpAndSettle();
    expect(find.byType(SkinHero), findsNothing);
    expect(find.byType(Card), findsWidgets);
  });
}
