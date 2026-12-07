import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:priota/app/router.dart';
import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/core/locale_controller.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([initializeDateFormatting('da'), initializeDateFormatting('en_GB')]);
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
          builder: (context, _) => MaterialApp.router(
            title: 'Priota',
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            locale: widget.locale.locale.locale,
            supportedLocales: supportedLocales,
            localizationsDelegates: localizationsDelegates,
            theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
            darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark, useMaterial3: true),
            builder: (context, child) => switch (widget.auth.status) {
              AuthStatus.loading => const Scaffold(body: Center(child: CircularProgressIndicator())),
              AuthStatus.offline => _Offline(onRetry: widget.auth.bootstrap),
              _ => child!,
            },
          ),
        ),
      ),
    );
  }
}

class _Offline extends StatelessWidget {
  const _Offline({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final m = CommonMessages.of(context);
    return Scaffold(
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(m.somethingWentWrong),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(m.tryAgain)),
        ]),
      ),
    );
  }
}
