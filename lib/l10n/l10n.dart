// The UI languages: Danish (the source), English and Greenlandic (`kl`).
//
// Texts live in message modules, one per area, mirroring Theta's own
// `defineMessages` (next-app/lib/i18n): lib/l10n/theta/ holds Theta's modules
// imported by tool/i18n/import.mjs, lib/l10n/app/ holds Priota's own.
//
//   final m = CGroupMessages.of(context);
//   Text(m.join);
//   Text(m.members(group.memberCount));
//
// No UI text inline in a widget: see docs/dev/CONVENTIONS.md.

import 'package:cupertino_ui/cupertino_ui.dart';
// Only the widgets' delegate comes from here now; Material's and
// Cupertino's moved to material_ui and cupertino_ui (Flutter 3.47+).
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

export 'package:intl/intl.dart' show DateFormat, NumberFormat;

export 'rich.dart';

enum AppLocale {
  da,
  en,
  kl;

  Locale get locale => Locale(name);

  /// For dates and numbers. Greenlandic formats as Danish, as Theta does
  /// (`INTL_TAG` in next-app/lib/i18n/core.ts).
  String get intlTag => switch (this) {
    AppLocale.da => 'da',
    AppLocale.en => 'en_GB',
    AppLocale.kl => 'da',
  };

  /// The name in its own language, for the language picker.
  String get nativeName => switch (this) {
    AppLocale.da => 'Dansk',
    AppLocale.en => 'English',
    AppLocale.kl => 'Kalaallisut',
  };

  static AppLocale? tryParse(String? code) {
    for (final l in AppLocale.values) {
      if (l.name == code) return l;
    }
    return null;
  }
}

const supportedLocales = [Locale('da'), Locale('en'), Locale('kl')];

/// The UI language right now, for code without a BuildContext (models'
/// fallback labels, the API client's own error texts). LocaleController
/// keeps it in step; widgets use [appLocaleOf].
AppLocale activeLocale = AppLocale.da;

AppLocale appLocaleOf(BuildContext context) =>
    AppLocale.tryParse(Localizations.maybeLocaleOf(context)?.languageCode) ??
    AppLocale.da;

/// Flutter ships no Greenlandic for its own widgets (date pickers, "Copy",
/// "Back"…). These delegates answer `kl` with the Danish ones.
const localizationsDelegates = <LocalizationsDelegate<dynamic>>[
  _KlFallback<MaterialLocalizations>(GlobalMaterialLocalizations.delegate),
  _KlFallback<WidgetsLocalizations>(GlobalWidgetsLocalizations.delegate),
  _KlFallback<CupertinoLocalizations>(GlobalCupertinoLocalizations.delegate),
];

class _KlFallback<T> extends LocalizationsDelegate<T> {
  const _KlFallback(this.inner);

  final LocalizationsDelegate<T> inner;

  Locale _map(Locale l) => l.languageCode == 'kl' ? const Locale('da') : l;

  @override
  bool isSupported(Locale locale) => inner.isSupported(_map(locale));

  @override
  Future<T> load(Locale locale) => inner.load(_map(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<T> old) => false;

  @override
  Type get type => T;
}

/// The stand-in for a function message nobody has ported yet. Visible on
/// purpose, so a missing port is noticed rather than shipped.
String todoMessage(String id, List<Object?> args) {
  assert(() {
    debugPrint('i18n TODO: $id');
    return true;
  }());
  final shown = args.where((a) => a != null).join(', ');
  return shown.isEmpty ? '⟨$id⟩' : '⟨$id: $shown⟩';
}

// Grammar helpers ported from next-app/lib/i18n/core.ts.

/// Greenlandic case ending after a name: "-mut" after a vowel, "-imut" after
/// a consonant; a trailing number counts by how it is read in Danish.
String klCase(String name, String afterVowel, String afterConsonant) {
  final digits = RegExp(r'(\d+)$').firstMatch(name);
  final vowel = digits != null
      ? _readsWithVowel(int.parse(digits.group(1)!))
      : RegExp(r'[aeiouyæøå]$', caseSensitive: false).hasMatch(name);
  return '$name${vowel ? afterVowel : afterConsonant}';
}

/// Danish genitive: "Anders'" after s/x/z, else "Annas".
String daGenitive(String name) =>
    RegExp(r'[sxz]$', caseSensitive: false).hasMatch(name)
    ? "$name'"
    : '${name}s';

/// A number with a Greenlandic ending chosen by how the number is read.
String klNum(num n, String afterVowel, String afterConsonant) =>
    '${_daNumber(n)}${_readsWithVowel(n.toInt()) ? afterVowel : afterConsonant}';

String _daNumber(num n) {
  final s = n.toInt().abs().toString();
  final b = StringBuffer(n < 0 ? '-' : '');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

const _daNumVowel = 'ccvvvcccvvvvcccccccc';
const _daTensVowel = '  vvvccccc';

bool _readsWithVowel(int n) {
  final r = n % 100;
  if (n >= 100 && r == 0) return n % 1000 != 0;
  return r < 20 ? _daNumVowel[r] == 'v' : _daTensVowel[r ~/ 10] == 'v';
}

@visibleForTesting
bool readsWithVowelForTest(int n) => _readsWithVowel(n);
