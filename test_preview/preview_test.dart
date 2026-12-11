// ignore_for_file: invalid_use_of_visible_for_testing_member
// Screenshots of Priota in every skin (build/preview/; tool/preview/publish.sh
// picks a set for docs/site/img/).
//
//   flutter test test_preview --update-goldens
//
// Not part of `flutter test` (that runs test/ only): pixels differ between
// macOS and Linux, so these are pictures to look at, not checks. They use
// the real fonts (Roboto from the Flutter SDK for Klassisk, Manrope and
// Bricolage for the skins) and the made-up Theta in demo_theta.dart.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/core/update/update_controller.dart';
import 'package:priota/features/events/widgets/event_map.dart';
import 'package:priota/main.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo_theta.dart';

String get _flutterRoot {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  final which = Process.runSync('which', ['flutter']).stdout.toString().trim();
  return File(which)
      .resolveSymbolicLinksSync()
      .replaceFirst(RegExp(r'/bin/flutter$'), '');
}

Future<void> _font(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(
      Future.value(
        ByteData.view(Uint8List.fromList(File(p).readAsBytesSync()).buffer),
      ),
    );
  }
  await loader.load();
}

Future<void> loadFonts() async {
  final material = '$_flutterRoot/bin/cache/artifacts/material_fonts';
  final roboto = [
    for (final w in ['Regular', 'Medium', 'Bold', 'Black'])
      '$material/Roboto-$w.ttf',
  ];
  await _font('Roboto', roboto);
  // Text with no font family is drawn in the test font (boxes); give that
  // name Roboto so Klassisk reads as it does on a phone.
  await _font('FlutterTest', roboto);
  await _font('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
  await _font('Manrope', [
    for (final w in [400, 600, 700, 800]) 'assets/fonts/Manrope-$w.ttf',
  ]);
  await _font('Bricolage', [
    for (final w in [400, 600, 700, 800]) 'assets/fonts/Bricolage-$w.ttf',
  ]);
}

const sizes = {'desktop': Size(1440, 1000), 'mobil': Size(390, 844)};

/// Pages to photograph: file name → path.
const pages = {
  'feed': '/feed',
  'grupper': '/grupper',
  'gruppe': '/grupper/friluftsliv-aarhus',
  'opslag': '/opslag/101',
  'beskeder': '/beskeder',
  'samtale': '/beskeder/1',
  'notifikationer': '/notifikationer',
  'begivenheder': '/begivenheder',
  'begivenhed': '/begivenheder/201',
  'udseende': '/indstillinger/udseende',
  // With a newer Priota on GitHub (see _updates): the settings page and the
  // feed's card.
  'opdateringer': '/indstillinger/opdateringer',
  'opdatering-feed': '/feed',
};

/// An update check that finds 1.0.99 for the update pages; none elsewhere.
UpdateController? _updates(String page) => page.startsWith('opdater')
    ? UpdateController(
        platform: TargetPlatform.android,
        currentVersion: kAppVersion,
        client: () => MockClient(
          (_) async => http.Response(
            jsonEncode({
              'tag_name': 'v1.0.99',
              'html_url':
                  'https://github.com/eirenetech/priota/releases/tag/v1.0.99',
              'assets': [
                {
                  'name': 'priota-v1.0.99-android.apk',
                  'browser_download_url': 'https://github.com/eirenetech/priota/releases/download/v1.0.99/priota-v1.0.99-android.apk',
                },
              ],
            }),
            200,
          ),
        ),
      )
    : null;

const skins = [
  'klassisk',
  'futuristisk',
  'tegneserie',
  'nordlys',
  'blommeklip',
];

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

void main() {
  setUpAll(() async {
    // No map tiles offline: the map draws its frame and the pin.
    EventMap.showTiles = false;
    await loadFonts();
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });

  for (final skinId in skins) {
    for (final size in sizes.entries) {
      for (final page in pages.entries) {
        testWidgets(
          '$skinId ${size.key} ${page.key}',
          timeout: const Timeout(Duration(seconds: 90)),
          (tester) async {
            tester.view.physicalSize = size.value;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            SharedPreferences.setMockInitialValues({
              'priota_skin': skinId,
              'priota_locale': 'da',
            });
            FlutterSecureStorage.setMockInitialValues({
              'theta_session_token': 'demo',
            });

            final auth = AuthController(
              api: ApiClient(httpClient: demoTheta()),
            );
            final locale = LocaleController(auth);
            final skinsController = SkinController(bundle: rootBundle);
            // Assets load outside the test's fake clock, or they never arrive.
            final updates = _updates(page.key);
            await tester.runAsync(() async {
              await locale.load();
              await skinsController.load();
              await updates?.load();
            });
            expect(skinsController.skin.id, skinId);

            await tester.pumpWidget(
              PriotaApp(
                auth: auth,
                locale: locale,
                skins: skinsController,
                updates: updates,
              ),
            );
            await auth.bootstrap();
            await _settle(tester);

            final ctx = tester.element(find.byType(Navigator).first);
            GoRouter.of(ctx).go(page.value);
            await _settle(tester);

            // Decode the skin's illustration before the picture is taken.
            final hero = skinsController.skin.heroAsset;
            if (hero != null) {
              await tester.runAsync(() async {
                await precacheImage(
                  AssetImage(hero),
                  tester.element(find.byType(Navigator).first),
                );
              });
              await _settle(tester);
            }

            await expectLater(
              find.byType(PriotaApp),
              matchesGoldenFile(
                '../build/preview/$skinId/${page.key}-${size.key}.png',
              ),
            );
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  test('skins are known', () => expect(Skins.builtIns.length, 3));
}
