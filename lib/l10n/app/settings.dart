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

  /// The legal and static pages show a short intro here and the full text
  /// on the web (their text is not in Theta's message modules).
  String get infoFullTextOnWeb => _t(
    'Den fulde tekst står på Thetas hjemmeside.',
    'The full text is on Theta\'s website.',
  );

  String get termsTitle => _t('Vilkår for brug', 'Terms of use');
  String get termsIntro =>
      _t('Vilkårene for at bruge Theta.', 'The terms for using Theta.');
  String get privacyIntro => _t(
    'Hvordan Theta behandler dine oplysninger.',
    'How Theta handles your information.',
  );
  String get accessibilityTitle => _t('Tilgængelighed', 'Accessibility');
  String get accessibilityIntro => _t(
    'Hvordan Theta kan bruges med skærmlæser, tastatur, større tekst og høj '
        'kontrast, og hvor langt Theta er med hvert krav i WCAG 2.1.',
    'How Theta can be used with a screen reader, keyboard, larger text and '
        'high contrast, and how far Theta has come with each requirement in '
        'WCAG 2.1.',
  );
  String get childSafetyTitle => _t('Børnesikkerhed', 'Child safety');
  String get childSafetyIntro => _t(
    'Thetas standarder mod seksuelt misbrug og udnyttelse af børn.',
    'Theta\'s standards against child sexual abuse and exploitation.',
  );
}
