import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:priota/app/router.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    initializeDateFormatting('da'),
    initializeDateFormatting('en_GB'),
  ]);
  final auth = AuthController();
  final locale = LocaleController(auth);
  await locale.load();
  runApp(PriotaApp(auth: auth, locale: locale));
  await auth.bootstrap();
}

class PriotaApp extends StatefulWidget {
  const PriotaApp({super.key, required this.auth, required this.locale});

  final AuthController auth;
  final LocaleController locale;

  @override
  State<PriotaApp> createState() => _PriotaAppState();
}

class _PriotaAppState extends State<PriotaApp> {
  late final GoRouter _router = buildRouter(widget.auth);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Design comes later (docs/plan/frontend-port.md): plain Material for now.
    const seed = Color(0xFF3D5A80);
    return AppScope(
      auth: widget.auth,
      child: LocaleScope(
        controller: widget.locale,
        child: ListenableBuilder(
          listenable: Listenable.merge([widget.auth, widget.locale]),
          builder: (context, _) {
            final me = widget.auth.me;
            final highContrast = me?.highContrast ?? false;
            return MaterialApp.router(
              title: 'Priota',
              debugShowCheckedModeBanner: false,
              routerConfig: _router,
              locale: widget.locale.locale.locale,
              supportedLocales: supportedLocales,
              localizationsDelegates: localizationsDelegates,
              // The appearance the account chose (Indstillinger → Udseende),
              // shared with the web and Theta's app through `GET/PATCH /me`.
              themeMode: switch (me?.theme) {
                'light' => ThemeMode.light,
                'dark' => ThemeMode.dark,
                _ => ThemeMode.system,
              },
              theme: _theme(seed, Brightness.light, highContrast),
              darkTheme: _theme(seed, Brightness.dark, highContrast),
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
                  child: page,
                );
              },
            );
          },
        ),
      ),
    );
  }

  static ThemeData _theme(
    Color seed,
    Brightness brightness,
    bool highContrast,
  ) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      contrastLevel: highContrast ? 1.0 : 0.0,
    ),
  );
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
