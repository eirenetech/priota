// A harness for the skin tests of the feed, posts and groups: like
// test/features/groups/helpers.dart's pumpScreen, with the skin's theme and
// the desk behind the page (as lib/main.dart and the page transitions do).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';

import '../features/groups/helpers.dart';

/// The skins every screen is checked in.
const testedSkins = [Skins.classic, Skins.futuristic, Skins.cartoon];

/// The widths every screen is checked at: a phone and a desktop window.
const testedSizes = [Size(400, 860), Size(1280, 900)];

/// Pumps [child] in [skin] at [size]; pushed paths land in [pushed].
Future<void> pumpSkinned(
  WidgetTester tester,
  Widget child, {
  required Skin skin,
  required http.Client client,
  Size size = const Size(1280, 900),
  List<String>? pushed,
  Map<String, dynamic>? me,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = signedIn(client, me: me);
  final router = GoRouter(
    initialLocation: '/test',
    routes: [
      GoRoute(
        path: '/test',
        builder: (_, _) => skin.isClassic ? child : SkinDesk(child: child),
      ),
    ],
    errorBuilder: (_, s) {
      pushed?.add(s.uri.toString());
      return Scaffold(body: Text('pushed:${s.uri}'));
    },
  );
  await tester.pumpWidget(
    AppScope(
      auth: auth,
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('da'),
        supportedLocales: supportedLocales,
        localizationsDelegates: localizationsDelegates,
        theme: skinTheme(skin, brightness: Brightness.light),
        darkTheme: skinTheme(skin, brightness: Brightness.dark),
        themeMode: skin.fixedBrightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// "futuristisk 400" for test names.
String skinCase(Skin skin, Size size) => '${skin.id} ${size.width.toInt()}';
