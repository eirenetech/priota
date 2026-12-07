import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/core/auth/auth_controller.dart';
import 'package:priota/l10n/l10n.dart';

/// The UI language, in Theta's native order: the account's `locale`, then the
/// answer given on this device, then Danish (docs/i18n/README.md upstream).
///
/// A choice is saved on the device and, signed in, written to the account
/// with `PATCH /me {locale}`, so it follows the person to the web and back.
class LocaleController extends ChangeNotifier {
  LocaleController(this.auth);

  static const _key = 'priota_locale';

  final AuthController auth;
  AppLocale locale = AppLocale.da;

  /// Whether a language was ever chosen on this device (the first-start
  /// question is asked only when not).
  bool answered = false;

  bool _syncedForUser = false;

  static const _dismissedKey = 'priota_locale_question_dismissed';

  /// ✕ on the first-start language card: "not now on this device". Danish
  /// stays, nothing is written to the account, and the card stays away.
  bool questionDismissed = false;

  Future<void> dismissQuestion() async {
    questionDismissed = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_dismissedKey, true);
    } catch (_) {}
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      questionDismissed = prefs.getBool(_dismissedKey) ?? false;
      final saved = AppLocale.tryParse(prefs.getString(_key));
      if (saved != null) {
        locale = saved;
        answered = true;
      }
    } catch (_) {}
    auth.api.locale = locale.name;
    activeLocale = locale;
    auth.addListener(_onAuth);
    _onAuth();
    notifyListeners();
  }

  @override
  void dispose() {
    auth.removeListener(_onAuth);
    super.dispose();
  }

  void _onAuth() {
    final me = auth.me;
    if (me == null) {
      _syncedForUser = false;
      return;
    }
    final accountLocale = AppLocale.tryParse(me.locale);
    if (accountLocale != null && accountLocale != locale) {
      // A choice made on another device follows the person here.
      _apply(accountLocale);
    } else if (accountLocale == null && answered && !_syncedForUser) {
      // The account never chose; give it the answer given on this device, once.
      _syncedForUser = true;
      _writeToAccount(locale);
    }
  }

  /// The language setting and the first-start question call this.
  Future<void> setLocale(AppLocale l) async {
    _apply(l);
    if (auth.status == AuthStatus.loggedIn) await _writeToAccount(l);
  }

  void _apply(AppLocale l) {
    locale = l;
    answered = true;
    activeLocale = l;
    auth.api.locale = l.name;
    SharedPreferences.getInstance()
        .then((p) => p.setString(_key, l.name))
        .catchError((_) => false);
    notifyListeners();
  }

  Future<void> _writeToAccount(AppLocale l) async {
    try {
      await auth.api.send('PATCH', '/me', body: {'locale': l.name});
      await auth.refreshMe();
    } catch (_) {
      // Saved on the device; the account catches up at the next change.
    }
  }
}

class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()!.notifier!;

  static LocaleController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LocaleScope>()!.notifier!;
}
