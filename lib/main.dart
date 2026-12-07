import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'auth/auth_controller.dart';
import 'ui/home_shell.dart';
import 'ui/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('da');
  final auth = AuthController();
  runApp(PriotaApp(auth: auth));
  await auth.bootstrap();
}

class PriotaApp extends StatefulWidget {
  const PriotaApp({super.key, required this.auth});

  final AuthController auth;

  @override
  State<PriotaApp> createState() => _PriotaAppState();
}

class _PriotaAppState extends State<PriotaApp> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_onAuth);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_onAuth);
    super.dispose();
  }

  /// When the session ends, drop any screens pushed over the tabs so the
  /// login screen is what shows.
  void _onAuth() {
    if (widget.auth.status != AuthStatus.loggedIn) {
      _navigator.currentState?.popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF3D5A80);
    return AppScope(
      auth: widget.auth,
      child: MaterialApp(
        navigatorKey: _navigator,
        title: 'Priota',
        debugShowCheckedModeBanner: false,
        locale: const Locale('da'),
        supportedLocales: const [Locale('da'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: seed,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const _Root(),
      ),
    );
  }
}

/// Login, offline, or the tabs, depending on the session.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final auth = AppScope.of(context);
    return switch (auth.status) {
      AuthStatus.loading => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      AuthStatus.offline => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Kunne ikke få forbindelse til Theta.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: auth.bootstrap,
                child: const Text('Prøv igen'),
              ),
            ],
          ),
        ),
      ),
      AuthStatus.loggedOut => const LoginScreen(),
      AuthStatus.loggedIn => const HomeShell(),
    };
  }
}
