import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin_catalog.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

const nordlys =
    '''{"version":1,"skin":{"id":"nordlys","name":"Nordlys","description":"Petrolblåt glas med mintgrønne lyskanter.","material":"glas","colors":{"canvas":"#081927","surface":"#103349","text":"#EFFCFF","accent":"#88F1D3","button":"#9BF1D8","buttonText":"#082924"}}}''';

Widget app(Skin skin, Widget child, {bool highContrast = false}) => MaterialApp(
  themeAnimationDuration: Duration.zero,
  theme: skinTheme(skin, brightness: Brightness.light),
  darkTheme: skinTheme(skin, brightness: Brightness.dark),
  themeMode: switch (skin.fixedBrightness) {
    Brightness.dark => ThemeMode.dark,
    _ => ThemeMode.light,
  },
  supportedLocales: supportedLocales,
  localizationsDelegates: localizationsDelegates,
  home: MediaQuery(
    data: MediaQueryData(
      highContrast: highContrast,
      size: const Size(1200, 900),
    ),
    child: Scaffold(
      body: SkinDesk(child: Center(child: child)),
    ),
  ),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('catalog', () {
    test('a package becomes a glass skin with a derived palette', () {
      final c = CatalogSkin.fromPackage(nordlys);
      expect(c.id, 'nordlys');
      expect(c.skin.isGlass, isTrue);
      expect(c.skin.font, 'Manrope');
      expect(c.skin.palette.canvas, const Color(0xff081927));
      expect(c.skin.builtIn, isFalse);
    });

    test('too little text contrast is refused', () {
      final bad = nordlys.replaceFirst('"text":"#EFFCFF"', '"text":"#103349"');
      expect(() => CatalogSkin.fromPackage(bad), throwsFormatException);
    });

    test('a built-in id or an odd id is refused', () {
      expect(
        () => CatalogSkin.fromPackage(
          nordlys.replaceAll('"nordlys"', '"klassisk"'),
        ),
        throwsFormatException,
      );
      expect(
        () => CatalogSkin.fromPackage(
          nordlys.replaceAll('"nordlys"', '"Nord lys"'),
        ),
        throwsFormatException,
      );
    });
  });

  group('controller', () {
    test(
      'Nordlys and Blommeklip ship with the app; the choice is kept',
      () async {
        final c = SkinController(bundle: rootBundle);
        await c.load();
        expect(c.skin, Skins.classic);
        expect(
          c.available.map((s) => s.id),
          containsAll([
            'klassisk',
            'futuristisk',
            'tegneserie',
            'nordlys',
            'blommeklip',
          ]),
        );
        await c.select(Skins.cartoon);

        final again = SkinController(bundle: rootBundle);
        await again.load();
        expect(again.skin.id, 'tegneserie');
        expect(
          again.canRemove(again.available.firstWhere((s) => s.id == 'nordlys')),
          isFalse,
        );
      },
    );

    test('the bundled catalog lists what is installed', () async {
      final c = SkinController(bundle: rootBundle);
      await c.load();
      final catalog = await c.fetchCatalog();
      expect(catalog.map((e) => e.id), ['nordlys', 'blommeklip']);
      expect(catalog.every(c.isInstalled), isTrue);
    });
  });

  for (final skin in Skins.builtIns) {
    testWidgets('${skin.id}: theme, panel, heading, brand and hero render', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          skin,
          SizedBox(
            width: 900,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SkinPageHeading('Dit feed'),
                const SkinPanel(
                  padding: EdgeInsets.all(16),
                  child: Text('Et opslag'),
                ),
                const PriotaBrand(subtitle: true),
                SkinHero(
                  label: 'Fremhævet begivenhed',
                  title: 'Åbent værksted',
                  subtitle: 'Tor. 10. december',
                  action: FilledButton(
                    onPressed: () {},
                    child: const Text('Se'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Et opslag'), findsOneWidget);
      expect(
        find.text('Dit feed'),
        skin.isClassic ? findsNothing : findsOneWidget,
      );
      expect(
        Theme.of(tester.element(find.text('Et opslag')))
            .extension<ActiveSkin>()!
            .skin,
        skin,
      );
    });
  }

  testWidgets('high contrast turns glass and paper into solid panels', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Skins.futuristic,
        const SkinPanel(child: Text('x')),
        highContrast: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GlassSurface), findsNothing);
    await tester.pumpWidget(
      app(Skins.futuristic, const SkinPanel(child: Text('x'))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
    await tester.pumpWidget(
      app(Skins.cartoon, const SkinPanel(child: Text('x'))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PaperSurface), findsOneWidget);
  });

  testWidgets('a long featured title grows the hero instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final skin in [Skins.futuristic, Skins.cartoon]) {
      await tester.pumpWidget(
        app(
          skin,
          SizedBox(
            width: 380,
            child: SkinHero(
              label: 'Fremhævet begivenhed',
              title: 'Åbent værksted for radioer, cykler og alt det andet der trænger',
              subtitle: 'Torsdag 10. december kl. 17.00 til 21.00 i Byens værksted på Vestergade',
              action: FilledButton(
                onPressed: () {},
                child: const Text('Se begivenhed'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Se begivenhed'), findsOneWidget);
    }
  });

  testWidgets(
    'switching live between Klassisk, glass and paper works in every frame',
    (tester) async {
      Widget buttons() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton(onPressed: () {}, child: const Text('Fyldt')),
          OutlinedButton(onPressed: () {}, child: const Text('Kant')),
          TextButton(onPressed: () {}, child: const Text('Tekst')),
          const Chip(label: Text('Chip')),
          const TextField(
            decoration: InputDecoration(labelText: 'Felt', hintText: 'Hint'),
          ),
        ],
      );
      for (final skin in [
        Skins.classic,
        Skins.futuristic,
        Skins.classic,
        Skins.cartoon,
        Skins.futuristic,
        Skins.classic,
      ]) {
        await tester.pumpWidget(
          app(
            skin,
            Material(type: MaterialType.transparency, child: buttons()),
          ),
        );
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 25));
          expect(
            tester.takeException(),
            isNull,
            reason: 'frame $i into ${skin.id}',
          );
        }
      }
    },
  );
}
