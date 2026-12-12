import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:priota/app/router.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/update/update_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';
import 'package:priota/modules/registry.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/surfaces.dart';
import 'package:priota/ui/linux_video_player.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerLinuxVideoPlayer();
  await Future.wait([
    initializeDateFormatting('da'),
    initializeDateFormatting('en_GB'),
  ]);
  final auth = AuthController();
  final locale = LocaleController(auth);
  final skins = SkinController();
  // Optional modules (read-aloud now, dictation later): docs/plan/moduler.md.
  final modules = ModuleRegistry.standard();
  await Future.wait([locale.load(), skins.load(), modules.load()]);
  // Whether there is a newer Priota (Linux and Android, unless switched off).
  final updates = UpdateController();
  runApp(
    PriotaApp(
      auth: auth,
      locale: locale,
      skins: skins,
      modules: modules,
      updates: updates,
    ),
  );
  unawaited(updates.load());
  await auth.bootstrap();
}

class PriotaApp extends StatefulWidget {
  const PriotaApp({
    super.key,
    required this.auth,
    required this.locale,
    this.skins,
    this.modules,
    this.updates,
  });

  final AuthController auth;
  final LocaleController locale;

  /// The skin (Klassisk, Futuristisk, Tegneserie, …); Klassisk when null.
  final SkinController? skins;

  /// The optional modules; none when null (tests).
  final ModuleRegistry? modules;

  /// The update check; none when null (tests).
  final UpdateController? updates;

  @override
  State<PriotaApp> createState() => _PriotaAppState();
}

class _PriotaAppState extends State<PriotaApp> {
  late final GoRouter _router = buildRouter(widget.auth);
  late final SkinController _skins = widget.skins ?? SkinController();
  late final ModuleRegistry _modules =
      widget.modules ?? ModuleRegistry(const []);
  late final UpdateController _updates =
      widget.updates ?? UpdateController.none();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      auth: widget.auth,
      child: LocaleScope(
        controller: widget.locale,
        child: ModuleScope(
          registry: _modules,
          child: UpdateScope(
            controller: _updates,
            child: SkinScope(
              controller: _skins,
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  widget.auth,
                  widget.locale,
                  _skins,
                ]),
                builder: (context, _) {
                  final me = widget.auth.me;
                  final highContrast = me?.highContrast ?? false;
                  final skin = _skins.skin;
                  return MaterialApp.router(
                    title: 'Priota',
                    debugShowCheckedModeBanner: false,
                    routerConfig: _router,
                    // A skin switch is instant (as in the design prototype):
                    // animating between Klassisk's and a skin's component themes
                    // mixes text styles that cannot be interpolated.
                    themeAnimationDuration: Duration.zero,
                    locale: widget.locale.locale.locale,
                    supportedLocales: supportedLocales,
                    localizationsDelegates: localizationsDelegates,
                    // The appearance the account chose (Indstillinger → Udseende),
                    // shared with the web and Theta's app through `GET/PATCH /me`.
                    // Glass skins are dark and paper skins light; Klassisk follows
                    // the account.
                    themeMode: switch (skin.fixedBrightness) {
                      Brightness.dark => ThemeMode.dark,
                      Brightness.light => ThemeMode.light,
                      null => switch (me?.theme) {
                        'light' => ThemeMode.light,
                        'dark' => ThemeMode.dark,
                        _ => ThemeMode.system,
                      },
                    },
                    theme: skinTheme(
                      skin,
                      brightness: Brightness.light,
                      highContrast: highContrast,
                    ),
                    darkTheme: skinTheme(
                      skin,
                      brightness: Brightness.dark,
                      highContrast: highContrast,
                    ),
                    builder: (context, child) {
                      final page = switch (widget.auth.status) {
                        AuthStatus.loading => const Scaffold(
                          body: Center(child: CircularProgressIndicator()),
                        ),
                        AuthStatus.offline => _Offline(
                          onRetry: widget.auth.bootstrap,
                        ),
                        _ => child!,
                      };
                      final mq = MediaQuery.of(context);
                      return MediaQuery(
                        data: mq.copyWith(
                          // TEXT_PERCENT in next-app/lib/appearance.ts.
                          textScaler: _TextScaler(
                            mq.textScaler,
                            switch (me?.textSize) {
                              'small' => 0.9,
                              'large' => 1.15,
                              'larger' => 1.3,
                              _ => 1.0,
                            },
                          ),
                          boldText: mq.boldText || (me?.boldText ?? false),
                          highContrast: mq.highContrast || highContrast,
                        ),
                        // Glass and paper skins draw their desk behind
                        // everything (pages also carry their own, see skinTheme).
                        child: skin.isClassic ? page : SkinDesk(child: page),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The system's text scale times the account's text size.
class _TextScaler extends TextScaler {
  const _TextScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is _TextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}

class _Offline extends StatelessWidget {
  const _Offline({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final m = CommonMessages.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(m.somethingWentWrong),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: Text(m.tryAgain)),
          ],
        ),
      ),
    );
  }
}
