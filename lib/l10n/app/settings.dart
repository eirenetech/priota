// Priota-only texts for the settings area (settings, profile, search,
// notifications, reports, info). Theta's own texts come from lib/l10n/theta/;
// only what Theta has no text for lives here.
//
// Each text is one getter: `_t(da, en)` or `_t(da, en, kl)`. Without `kl`
// the Danish text is shown in Greenlandic, as Theta does for unreviewed keys.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class SettingsAppMessages {
  const SettingsAppMessages._(this.locale);

  final AppLocale locale;

  static const da = SettingsAppMessages._(AppLocale.da);
  static const en = SettingsAppMessages._(AppLocale.en);
  static const kl = SettingsAppMessages._(AppLocale.kl);

  static SettingsAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static SettingsAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));

  String _t(String da, String en, [String? kl]) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl ?? da,
  };

  // ---- settings ----

  String get openOnWeb => _t('Åbn på theta.dk', 'Open on theta.dk');

  // ---- notifications, profile, search ----

  /// The ⋯ in a profile's app bar (block / unblock).
  String get profileMoreActions => _t('Flere handlinger', 'More actions');

  /// `/forbind/{uid}`: the consent runs in the browser that started it.
  String get connectInBrowserIntro => _t(
    'En app vil forbinde sig til din Theta-konto. Godkend det i browseren, '
        'hvor du startede.',
    'An app wants to connect to your Theta account. Approve it in the '
        'browser where you started.',
  );

  String get connectOpenInBrowser =>
      _t('Åbn i browseren', 'Open in the browser');

  // ---- reports, info ----
}
