// Settings in the studio skins: the menu as a panel under the heading
// (narrow), and a page's panels with the menu panel beside them (wide).

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/features/settings/routes.dart';
import 'package:priota/theme/skin_widgets.dart';

import 'harness.dart';
import 'settings_test.dart' show accountTheta;

void main() {
  setUpHarness();

  for (final skin in [Skins.futuristic, Skins.cartoon]) {
    testWidgets('${skin.id} at 400: the menu under the heading', (
      tester,
    ) async {
      await pumpRoutes(
        tester,
        accountTheta(),
        routes: settingsRoutes,
        location: '/indstillinger',
        size: const Size(400, 800),
        skin: skin,
      );
      expect(
        find.widgetWithText(SkinPageHeading, 'Indstillinger'),
        findsOneWidget,
      );
      expect(find.text('Konto'), findsOneWidget);
      expect(find.byType(SkinPanel), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Konto'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(SkinPageHeading, 'Konto'), findsOneWidget);
      expect(find.text('Profiloplysninger'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('${skin.id} at 1280: Konto with the menu panel beside it', (
      tester,
    ) async {
      await pumpRoutes(
        tester,
        accountTheta(),
        routes: settingsRoutes,
        location: '/indstillinger',
        size: const Size(1280, 900),
        skin: skin,
      );
      expect(find.widgetWithText(SkinPageHeading, 'Konto'), findsOneWidget);
      expect(find.text('Profiloplysninger'), findsOneWidget);
      expect(find.text('Privatliv'), findsOneWidget);
      // The menu and every card are panels.
      expect(find.byType(SkinPanel), findsAtLeastNWidgets(3));
      expect(find.text('Indstillinger · Konto'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Klassisk keeps its app bar title and cards', (tester) async {
    await pumpRoutes(
      tester,
      accountTheta(),
      routes: settingsRoutes,
      location: '/indstillinger',
      size: const Size(1280, 900),
      skin: Skins.classic,
    );
    expect(find.text('Indstillinger · Konto'), findsOneWidget);
    expect(find.byType(Card), findsWidgets);
    expect(find.byType(GlassSurface), findsNothing);
    expect(find.byType(PaperSurface), findsNothing);
  });
}
