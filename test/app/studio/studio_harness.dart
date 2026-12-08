// Helpers for the studio shell's and the skin picker's tests: a fake Theta,
// the app's scopes and theme for a skin, at a window size.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';

http.Response okJson(Object? data, {bool paged = false}) => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      'data': data,
      if (paged)
        'page': {
          'nextCursor': null,
          'prevCursor': null,
          'hasMore': false,
          'limit': 100,
        },
      'meta': {'requestId': 'test'},
    }),
  ),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> studioMe({int notes = 3, int dms = 2}) => {
  'id': 1,
  'name': 'Sofie Holm',
  'email': 'sofie@example.org',
  'avatar': {'small': null, 'medium': null, 'large': null},
  'badges': {
    'unreadNotificationCount': notes,
    'unreadConversationCount': dms,
    'hasUnseenDmActivity': false,
  },
  'locale': 'da',
  'theme': 'system',
  'highContrast': false,
};

Map<String, dynamic> groupJson(
  int id,
  String slug,
  String name, {
  bool favourite = false,
}) => {
  'id': id,
  'slug': slug,
  'name': name,
  'privacyLevel': 'public_group',
  'memberCount': 12,
  'viewerMembership': {
    'status': 'active',
    'role': 'member',
    'isFavourite': favourite,
  },
};

/// A fake Theta: `/me`, the viewer's groups, empty lists otherwise. Every
/// request lands in [log].
class StudioTheta {
  StudioTheta({this.groups, this.me});

  final List<Map<String, dynamic>>? groups;
  final Map<String, dynamic>? me;
  final log = <http.Request>[];

  late final client = MockClient((req) async {
    log.add(req);
    final path = req.url.path.replaceFirst('/api/v1', '');
    if (path == '/me') return okJson(me ?? studioMe());
    if (path == '/groups') {
      return okJson(
        groups ??
            [
              groupJson(1, 'friluftsliv', 'Friluftsliv Aarhus'),
              groupJson(2, 'vaerksted', 'Byens værksted', favourite: true),
              groupJson(3, 'spisning', 'Fællesspisning', favourite: true),
            ],
        paged: true,
      );
    }
    return okJson(const [], paged: true);
  });

  Iterable<http.Request> calls(String path) =>
      log.where((r) => r.url.path.replaceFirst('/api/v1', '') == path);

  AuthController auth() {
    final a = AuthController(api: ApiClient(httpClient: client)..token = 'tok');
    a.me = Me.fromJson(me ?? studioMe());
    a.status = AuthStatus.loggedIn;
    return a;
  }
}

void setUpStudio() {
  setUpAll(() async {
    await initializeDateFormatting('da');
    await initializeDateFormatting('en_GB');
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });
}

/// Pumps [router] as the app does (lib/main.dart): the skin's theme, the
/// desk behind glass and paper, high contrast when asked.
Future<void> pumpStudioApp(
  WidgetTester tester, {
  required AuthController auth,
  required SkinController skins,
  required GoRouter router,
  Size size = const Size(1280, 900),
  bool highContrast = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final locale = LocaleController(auth)..locale = AppLocale.da;
  await tester.pumpWidget(
    AppScope(
      auth: auth,
      child: LocaleScope(
        controller: locale,
        child: SkinScope(
          controller: skins,
          child: ListenableBuilder(
            listenable: skins,
            builder: (context, _) {
              final skin = skins.skin;
              return MaterialApp.router(
                routerConfig: router,
                locale: locale.locale.locale,
                supportedLocales: supportedLocales,
                localizationsDelegates: localizationsDelegates,
                themeMode: switch (skin.fixedBrightness) {
                  Brightness.dark => ThemeMode.dark,
                  _ => ThemeMode.light,
                },
                theme: skinTheme(skin, brightness: Brightness.light),
                darkTheme: skinTheme(skin, brightness: Brightness.dark),
                builder: (context, child) {
                  final mq = MediaQuery.of(context);
                  return MediaQuery(
                    data: mq.copyWith(
                      highContrast: mq.highContrast || highContrast,
                    ),
                    child: skin.isClassic ? child! : SkinDesk(child: child!),
                  );
                },
              );
            },
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The app's bundled skin catalog (assets/skins/catalog/), read from disk
/// once and served at once: a real asset load would wait outside the
/// widget test's fake clock.
class CatalogBundle extends CachingAssetBundle {
  static final _files = <String, String>{
    for (final f in Directory('assets/skins/catalog').listSync())
      if (f is File && f.path.endsWith('.json'))
        'assets/skins/catalog/${f.uri.pathSegments.last}': f.readAsStringSync(),
  };

  @override
  Future<ByteData> load(String key) {
    final text = _files[key];
    if (text == null) return Future.error(FlutterError('No asset $key'));
    return SynchronousFuture(
      ByteData.sublistView(Uint8List.fromList(utf8.encode(text))),
    );
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    final text = _files[key];
    if (text == null) return Future.error(FlutterError('No asset $key'));
    return SynchronousFuture(text);
  }
}

/// A skin controller showing [skin], without the bundled catalog loaded.
SkinController skinsFor(Skin skin) {
  final c = SkinController();
  c.select(skin);
  return c;
}
