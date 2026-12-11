import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:priota/core/update/update_controller.dart';
import 'package:priota/features/settings/updates_screen.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object?> release(
  String tag, {
  bool prerelease = false,
  String page = 'https://github.com/eirenetech/priota/releases/tag/',
}) => {
  'tag_name': tag,
  'html_url': '$page$tag',
  'draft': false,
  'prerelease': prerelease,
  'assets': [
    {
      'name': 'priota-$tag-linux-x64.tar.gz',
      'browser_download_url':
          'https://github.com/eirenetech/priota/releases/download/$tag/priota-$tag-linux-x64.tar.gz',
    },
    {
      'name': 'priota-$tag-android.apk',
      'browser_download_url':
          'https://github.com/eirenetech/priota/releases/download/$tag/priota-$tag-android.apk',
    },
  ],
};

/// GitHub answering [body] with [status]; the requests it got.
(http.Client Function(), List<http.Request>) github(
  Object? body, {
  int status = 200,
}) {
  final requests = <http.Request>[];
  http.Client client() => MockClient((req) async {
    requests.add(req);
    return http.Response(jsonEncode(body), status);
  });
  return (client, requests);
}

final t0 = DateTime(2026, 12, 12, 9);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('kAppVersion is pubspec.yaml\'s version', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final m = RegExp(
      r'^version: (\d+\.\d+\.\d+)\+\d+$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(m, isNotNull);
    expect(kAppVersion, m!.group(1));
  });

  test('versions compare by number', () {
    expect(parseVersion('v1.0.10'), [1, 0, 10]);
    expect(parseVersion('1.2.3'), [1, 2, 3]);
    expect(parseVersion('android-test-1'), isNull);
    expect(parseVersion('v1.0'), isNull);
    expect(isNewerVersion('1.0.10', '1.0.9'), isTrue);
    expect(isNewerVersion('v2.0.0', '1.9.9'), isTrue);
    expect(isNewerVersion('1.0.5', '1.0.5'), isFalse);
    expect(isNewerVersion('1.0.4', '1.0.5'), isFalse);
    expect(isNewerVersion('junk', '1.0.5'), isFalse);
  });

  group('ReleaseInfo.fromGitHub', () {
    test('the APK on Android, the page elsewhere', () {
      final a = ReleaseInfo.fromGitHub(
        release('v1.0.6'),
        TargetPlatform.android,
      )!;
      expect(a.version, '1.0.6');
      expect(a.getUrl, endsWith('/v1.0.6/priota-v1.0.6-android.apk'));
      final l = ReleaseInfo.fromGitHub(
        release('v1.0.6'),
        TargetPlatform.linux,
      )!;
      expect(l.downloadUrl, isNull);
      expect(
        l.getUrl,
        'https://github.com/eirenetech/priota/releases/tag/v1.0.6',
      );
    });

    test('no prereleases, odd tags or links off github.com', () {
      const p = TargetPlatform.linux;
      expect(
        ReleaseInfo.fromGitHub(release('v1.0.6', prerelease: true), p),
        isNull,
      );
      expect(ReleaseInfo.fromGitHub(release('android-test-2'), p), isNull);
      expect(
        ReleaseInfo.fromGitHub(
          release('v1.0.6', page: 'https://example.com/'),
          p,
        ),
        isNull,
      );
      expect(ReleaseInfo.fromGitHub('nonsense', p), isNull);
    });
  });

  group('UpdateController', () {
    test('asks GitHub at start and finds a newer version', () async {
      final (client, requests) = github(release('v1.0.6'));
      final c = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
        now: () => t0,
        currentVersion: '1.0.5',
      );
      await c.load();
      expect(requests, hasLength(1));
      final req = requests.single;
      expect(req.url.toString(), kLatestReleaseApi);
      // Nothing about the reader: no token, no cookie, a plain agent.
      expect(
        req.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('authorization')),
      );
      expect(
        req.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains('cookie')),
      );
      expect(req.headers['User-Agent'], 'Priota');
      expect(c.status, UpdateStatus.available);
      expect(c.available!.version, '1.0.6');
      expect(c.nudge, isNotNull);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt(UpdateController.lastCheckKey),
        t0.millisecondsSinceEpoch,
      );
    });

    test('the same version is up to date', () async {
      final (client, _) = github(release('v1.0.5'));
      final c = UpdateController(
        client: client,
        platform: TargetPlatform.android,
        now: () => t0,
        currentVersion: '1.0.5',
      );
      await c.load();
      expect(c.status, UpdateStatus.upToDate);
      expect(c.available, isNull);
      expect(c.nudge, isNull);
    });

    test('at most once in 20 hours, the last answer kept', () async {
      SharedPreferences.setMockInitialValues({
        UpdateController.lastCheckKey: t0
            .subtract(const Duration(hours: 3))
            .millisecondsSinceEpoch,
        UpdateController.latestKey: jsonEncode({
          'version': '1.0.6',
          'page': 'https://github.com/eirenetech/priota/releases/tag/v1.0.6',
        }),
      });
      final (client, requests) = github(release('v1.0.7'));
      final c = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
        now: () => t0,
        currentVersion: '1.0.5',
      );
      await c.load();
      expect(requests, isEmpty);
      expect(c.available!.version, '1.0.6');

      // A day later it asks again.
      final later = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
        now: () => t0.add(const Duration(hours: 20)),
        currentVersion: '1.0.5',
      );
      await later.load();
      expect(requests, hasLength(1));
      expect(later.available!.version, '1.0.7');
    });

    test('switched off, or not Linux or Android: no request', () async {
      final (client, requests) = github(release('v1.0.6'));
      for (final p in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        final c = UpdateController(client: client, platform: p);
        await c.load();
        await c.check();
        expect(c.supported, isFalse);
      }
      SharedPreferences.setMockInitialValues({
        UpdateController.enabledKey: false,
      });
      final off = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
      );
      await off.load();
      expect(off.enabled, isFalse);
      expect(requests, isEmpty);

      // "Tjek nu" still asks, and switching on asks too.
      await off.check();
      expect(requests, hasLength(1));
      await off.setEnabled(true);
      expect(requests, hasLength(2));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(UpdateController.enabledKey), isTrue);
    });

    test('GitHub down: failed, and asked again next start', () async {
      final (client, _) = github({'message': 'x'}, status: 503);
      final c = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
        now: () => t0,
      );
      await c.load();
      expect(c.status, UpdateStatus.failed);
      expect(c.available, isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt(UpdateController.lastCheckKey), isNull);

      final broken = UpdateController(
        client: () => MockClient((_) async => throw const SocketException('x')),
        platform: TargetPlatform.linux,
      );
      await broken.check();
      expect(broken.status, UpdateStatus.failed);
    });

    test('"Ikke nu" puts the card away until the next version', () async {
      final (client, _) = github(release('v1.0.6'));
      final c = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
        now: () => t0,
        currentVersion: '1.0.5',
      );
      await c.load();
      await c.dismiss();
      expect(c.nudge, isNull);
      expect(c.available, isNotNull, reason: 'Settings still show it.');

      final again = UpdateController(
        client: client,
        platform: TargetPlatform.linux,
        now: () => t0,
        currentVersion: '1.0.5',
      );
      await again.load();
      expect(again.nudge, isNull);

      final (newer, _) = github(release('v1.0.7'));
      final next = UpdateController(
        client: newer,
        platform: TargetPlatform.linux,
        now: () => t0.add(const Duration(days: 2)),
        currentVersion: '1.0.5',
      );
      await next.load();
      expect(next.nudge!.version, '1.0.7');
    });
  });

  group('screens', () {
    Widget app(Skin skin, UpdateController c, Widget child) => MaterialApp(
      theme: skinTheme(skin, brightness: Brightness.light),
      darkTheme: skinTheme(skin, brightness: Brightness.dark),
      themeMode: skin.fixedBrightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      locale: const Locale('da'),
      supportedLocales: supportedLocales,
      localizationsDelegates: localizationsDelegates,
      home: UpdateScope(
        controller: c,
        child: SkinDesk(child: Scaffold(body: child)),
      ),
    );

    for (final skin in Skins.builtIns) {
      for (final platform in [TargetPlatform.android, TargetPlatform.linux]) {
        testWidgets('Opdateringer in ${skin.id} on ${platform.name}', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final (client, requests) = github(release('v1.0.6'));
          final c = UpdateController(
            client: client,
            platform: platform,
            now: () => t0,
            currentVersion: '1.0.5',
          );
          await tester.runAsync(c.load);
          await tester.pumpWidget(app(skin, c, const UpdatesList()));
          await tester.pump();
          expect(tester.takeException(), isNull);
          expect(find.text('Du har Priota $kAppVersion.'), findsOneWidget);
          expect(
            find.text('Se efter nye versioner automatisk'),
            findsOneWidget,
          );
          expect(find.text('Priota 1.0.6 er klar'), findsOneWidget);
          expect(find.text('Hent opdateringen'), findsOneWidget);
          final android = platform == TargetPlatform.android;
          expect(
            find.text('Se hvad der er nyt'),
            android ? findsOneWidget : findsNothing,
          );
          expect(
            find.textContaining('Obtainium'),
            android ? findsOneWidget : findsNothing,
          );

          await tester.tap(find.text('Tjek nu'));
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump();
          expect(requests, hasLength(2));

          await tester.tap(find.byType(Switch));
          await tester.pump();
          expect(c.enabled, isFalse);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('elsewhere the page says it only checks on Linux and Android', (
      tester,
    ) async {
      final c = UpdateController(platform: TargetPlatform.macOS);
      await tester.runAsync(c.load);
      await tester.pumpWidget(app(Skins.classic, c, const UpdatesList()));
      expect(find.textContaining('kun dér'), findsOneWidget);
      expect(find.byType(Switch), findsNothing);
    });

    testWidgets('the feed card shows a newer version and goes with "Ikke nu"', (
      tester,
    ) async {
      final (client, _) = github(release('v1.0.6'));
      final c = UpdateController(
        client: client,
        platform: TargetPlatform.android,
        now: () => t0,
        currentVersion: '1.0.5',
      );
      await tester.runAsync(c.load);
      await tester.pumpWidget(
        app(Skins.futuristic, c, ListView(children: const [UpdateNudge()])),
      );
      expect(find.text('Priota 1.0.6 er klar'), findsOneWidget);
      expect(find.textContaining('Du har 1.0.5.'), findsOneWidget);
      await tester.tap(find.byTooltip('Ikke nu'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(find.text('Priota 1.0.6 er klar'), findsNothing);
    });

    testWidgets('no card when up to date or without a check', (tester) async {
      await tester.pumpWidget(
        app(Skins.classic, UpdateController.none(), const UpdateNudge()),
      );
      expect(find.byIcon(Icons.system_update_outlined), findsNothing);
    });
  });
}
