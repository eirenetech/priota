import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/modules/modules.dart';
import 'package:priota/modules/read_aloud/read_aloud_module.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

Widget app(Skin skin, ModuleRegistry registry, {Locale? locale}) => MaterialApp(
  theme: skinTheme(skin, brightness: Brightness.light),
  darkTheme: skinTheme(skin, brightness: Brightness.dark),
  themeMode: switch (skin.fixedBrightness) {
    Brightness.dark => ThemeMode.dark,
    _ => ThemeMode.light,
  },
  locale: locale ?? const Locale('da'),
  supportedLocales: supportedLocales,
  localizationsDelegates: localizationsDelegates,
  home: ModuleScope(
    registry: registry,
    child: const SkinDesk(child: ModulesScreen()),
  ),
);

Future<(ModuleRegistry, ReadAloudModule)> loaded(
  WidgetTester tester, {
  TargetPlatform platform = TargetPlatform.linux,
  Set<String> installed = const {'spd-say'},
}) async {
  final readAloud = ReadAloudModule(
    runner: FakeRunner(installed: installed, sayVoices: sayVoicesOutput),
    platform: platform,
  );
  final r = ModuleRegistry([
    readAloud,
    FakeModule('stable', platforms: const {TargetPlatform.android}),
  ], platform: platform);
  await tester.runAsync(r.load);
  return (r, readAloud);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final skin in Skins.builtIns) {
    for (final width in [400.0, 1280.0]) {
      testWidgets('renders in ${skin.id} at ${width.toInt()} px', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final (r, readAloud) = await loaded(tester);

        await tester.pumpWidget(app(skin, r));
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('Oplæsning'), findsOneWidget);
        expect(find.text('Eksperimentel'), findsOneWidget);
        expect(find.text('Virker på denne computer'), findsOneWidget);
        expect(find.text('Ikke på denne enhed'), findsOneWidget);
        if (!skin.isClassic) {
          expect(find.byType(SkinPanel), findsNWidgets(2));
        }

        // Switched on, its own settings show (engine, try button).
        final switches = find.byType(Switch);
        expect(tester.widget<Switch>(switches.first).value, isFalse);
        await tester.tap(switches.first);
        await tester.pump();
        expect(r.isEnabled(readAloud), isTrue);
        await tester.runAsync(() => Future<void>.delayed(Duration.zero));
        await tester.pump();
        expect(find.text('Prøv oplæsning'), findsOneWidget);
        expect(find.text('Talesyntese: speech-dispatcher'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // The module of another platform cannot be switched on.
        expect(tester.widget<Switch>(switches.last).onChanged, isNull);
      });
    }
  }

  testWidgets('Linux without an engine says what to install', (tester) async {
    final (r, _) = await loaded(tester, installed: const {});
    await tester.pumpWidget(app(Skins.classic, r));
    await tester.pump();
    expect(find.textContaining('espeak-ng'), findsWidgets);
    expect(find.text('Ikke på denne enhed'), findsNWidgets(2));
  });

  testWidgets('on a phone read-aloud says it is not there yet (English)', (
    tester,
  ) async {
    final (r, _) = await loaded(tester, platform: TargetPlatform.android);
    await tester.pumpWidget(app(Skins.cartoon, r, locale: const Locale('en')));
    await tester.pump();
    expect(
      find.text('Not on phones yet: only Linux and macOS.'),
      findsOneWidget,
    );
    expect(find.text('Works on this device'), findsOneWidget);
  });

  testWidgets('macOS shows the voice', (tester) async {
    final (r, readAloud) = await loaded(
      tester,
      platform: TargetPlatform.macOS,
      installed: const {'say'},
    );
    await tester.runAsync(() => r.setEnabled(readAloud, true));
    await tester.pumpWidget(app(Skins.futuristic, r));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(find.text('Talesyntese: macOS, stemmen Sara'), findsOneWidget);
  });
}
