import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:priota/features/info/get_the_app_screen.dart';
import 'package:priota/features/info/info_api.dart';
import 'package:priota/features/info/routes.dart';
import 'package:priota/features/info/user_guide_screen.dart';
import 'package:priota/features/info/widgets.dart';
import 'package:priota/l10n/l10n.dart';

import '../settings/harness.dart';

final metaJson = {
  'version': '1',
  'release': {
    'version': '2.14.3',
    'commit': 'abc',
    'builtAt': '2026-12-01T10:00:00.000Z',
  },
  'latestApp': {'ios': '1.9.0', 'android': null},
  'policy': {
    'dmRequiresSharedGroup': true,
    'maxGroupDepth': 3,
    'groupRank': {
      'formula': 'P = …',
      'weights': {
        'sizeWeight': 1,
        'windowDays': 30,
        'dormantDays': 90,
        'knownGroupMaxMembers': 500,
      },
    },
  },
};

FakeTheta metaTheta() =>
    FakeTheta((req, path) => path == '/meta' ? ok(metaJson) : null);

void main() {
  setUpHarness();

  test('platformInfo parses release, apps and rank weights', () async {
    final theta = metaTheta();
    final info = await theta.api().platformInfo();
    expect(theta.last('/meta', 'GET'), isNotNull);
    expect(info.serverVersion, '2.14.3');
    expect(info.latestIos, '1.9.0');
    expect(info.latestAndroid, isNull);
    expect(info.rankWeights!['windowDays'], 30);
    expect(info.rankWeights!.keys.first, 'sizeWeight');
  });

  // Each info route works from its address, signed out.
  final pages = {
    '/om': 'Om Theta',
    '/om/anbefalet': 'Sådan virker Anbefalet',
    '/om/nyheder': 'Nyheder',
    '/privatlivspolitik': 'Privatlivspolitik',
    '/vilkaar-for-brug': 'Vilkår for brug',
    '/tilgaengelighed': 'Tilgængelighed',
    '/boernesikkerhed': 'Børnesikkerhed',
    '/hent-appen': 'Hent Theta',
  };
  for (final MapEntry(key: path, value: title) in pages.entries) {
    testWidgets('$path renders signed out', (tester) async {
      await pumpRoutes(
        tester,
        metaTheta(),
        routes: infoRoutes,
        location: path,
        signedIn: false,
      );
      expect(find.widgetWithText(AppBar, title), findsOneWidget);
    });
  }

  testWidgets('/om/brugervejledning renders signed out', (tester) async {
    await pumpRoutes(
      tester,
      metaTheta(),
      routes: [
        GoRoute(
          path: '/om/brugervejledning',
          builder: (c, s) => const UserGuideScreen(screenshots: false),
        ),
      ],
      location: '/om/brugervejledning',
      signedIn: false,
    );
    expect(
      find.widgetWithText(AppBar, 'Brugervejledning: Sådan kommer du i gang'),
      findsOneWidget,
    );
    expect(find.text('1. Sådan finder du grupper'), findsWidgets);
    // The app's steps, on choosing the app.
    await tester.tap(find.text('I appen'));
    await tester.pumpAndSettle();
    expect(find.byType(SegmentedButton<String>), findsOneWidget);
  });

  testWidgets('/om shows the FAQ and the server version', (tester) async {
    await pumpRoutes(
      tester,
      metaTheta(),
      routes: infoRoutes,
      location: '/om',
      signedIn: false,
    );
    expect(find.text('Theta-platformen'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Ofte stillede spørgsmål'), 300);
    await tester.tap(find.text('Theta').first);
    await tester.pumpAndSettle();
    expect(find.text('Hvad er Theta?'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('2.14'), 300);
    expect(find.textContaining('2.14'), findsOneWidget);
    expect(find.text('1.9.0'), findsOneWidget);
  });

  testWidgets('/om in English', (tester) async {
    await pumpRoutes(
      tester,
      metaTheta(),
      routes: infoRoutes,
      location: '/om',
      signedIn: false,
      locale: AppLocale.en,
    );
    expect(find.widgetWithText(AppBar, 'About Theta'), findsOneWidget);
  });

  testWidgets('/om/anbefalet: numbers from /meta; a failure offers retry', (
    tester,
  ) async {
    await pumpRoutes(
      tester,
      metaTheta(),
      routes: infoRoutes,
      location: '/om/anbefalet',
      signedIn: false,
    );
    expect(find.text('Det får en gruppe til at stå højere'), findsOneWidget);
    expect(find.text('knownGroupMaxMembers'), findsOneWidget);

    var calls = 0;
    final failing = FakeTheta((req, path) {
      if (path != '/meta') return null;
      calls++;
      return apiError('internal', 'Fejl', 500);
    });
    await pumpRoutes(
      tester,
      failing,
      routes: infoRoutes,
      location: '/om/anbefalet',
      signedIn: false,
    );
    expect(find.text('Siden kunne ikke indlæses.'), findsOneWidget);
    await tester.tap(find.text('Prøv igen'));
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  testWidgets('/hent-appen: a computer gets the web app first', (tester) async {
    await pumpScreen(
      tester,
      metaTheta(),
      const GetTheAppScreen(device: DeviceKind.desktop),
      signedIn: false,
    );
    expect(find.text('Som web-app'), findsOneWidget);
    expect(find.text('Computer'), findsOneWidget);
    expect(find.text('Fra App Store'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsWidgets);
  });

  testWidgets('FaqText: paragraphs, lists, bold and links', (tester) async {
    await pumpScreen(
      tester,
      metaTheta(),
      const Material(
        child: FaqText('Et **fedt** ord.\n\n- et\n- to\n\n[Læs](/om)'),
      ),
      signedIn: false,
    );
    expect(find.text('•'), findsNWidgets(2));
    expect(find.textContaining('fedt', findRichText: true), findsOneWidget);
    expect(find.textContaining('Læs', findRichText: true), findsOneWidget);
  });
}
