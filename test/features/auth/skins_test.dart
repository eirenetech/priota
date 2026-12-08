// Sign-in and sign-up in the studio skins: Priota's brand over the step's
// card, a glass or paper panel on the desk, at phone and desktop widths.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:priota/l10n/theta/auth.dart';
import 'package:priota/theme/skin_widgets.dart';

import 'harness.dart';

void main() {
  setUpAccountTests();
  const t = AuthMessages.da;

  for (final skin in [Skins.futuristic, Skins.cartoon]) {
    for (final width in [400.0, 1280.0]) {
      for (final page in ['/login', '/login/opret-konto']) {
        testWidgets('${skin.id} at $width: $page', (tester) async {
          final auth = await makeAuth(FakeTheta({}));
          await pumpAt(tester, auth, page, size: Size(width, 1000), skin: skin);
          expect(find.byType(PriotaBrand), findsOneWidget);
          expect(find.byType(SkinPanel), findsWidgets);
          expect(
            find.text(page == '/login' ? t.signInHeading : t.continueWithCode),
            findsWidgets,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('Klassisk has no brand card', (tester) async {
    final auth = await makeAuth(FakeTheta({}));
    await pumpAt(tester, auth, '/login', skin: Skins.classic);
    expect(find.byType(PriotaBrand), findsNothing);
    expect(find.byType(GlassSurface), findsNothing);
    expect(find.byType(PaperSurface), findsNothing);
  });
}
