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

  // /indstillinger/konto: the devices signed in (`GET /sessions`). Theta's
  // web has no such list; Priota shows it on the account page.
  String get accountSessionsHeading => _t('Aktive logins', 'Active sign-ins');
  String get accountSessionsIntro => _t(
    'Enheder og browsere, der er logget ind på din konto. Log en enhed ud, '
        'hvis du ikke kender den.',
    'Devices and browsers signed in to your account. Sign out a device you '
        'don\'t recognise.',
  );
  String get accountSessionThisDevice => _t('Denne enhed', 'This device');
  String get accountSessionUnknownDevice =>
      _t('Ukendt enhed', 'Unknown device');
  String accountSessionLastSeen(String when) =>
      _t('Sidst brugt $when', 'Last used $when');
  String accountSessionSignedIn(String when) =>
      _t('Logget ind $when', 'Signed in $when');
  String get accountSessionSignOutTitle =>
      _t('Log enheden ud?', 'Sign the device out?');
  String get accountSessionSignOutBody => _t(
    'Enheden skal logge ind igen for at bruge din konto.',
    'The device will have to sign in again to use your account.',
  );
  String get accountSessionSignedOut =>
      _t('Enheden er logget ud.', 'The device is signed out.');

  // /indstillinger/eksperimentelt: the calls card (upstream keeps these in
  // experiments/calls/messages.ts, which the i18n import does not read).
  String get experimentCallsTitle => _t('Opkald', 'Calls');
  String get experimentCallsIntro => _t(
    'Ring op med lyd eller video til dem, du skriver med. Begge skal have '
        'eksperimentet slået til.',
    'Call the people you write with, by voice or video. Both of you need the '
        'experiment switched on.',
  );

  // /indstillinger/notifikationer: the devices that get push. Theta's web
  // page has no such list (a browser only knows its own subscription).
  String get notifDevicesHeading =>
      _t('Enheder, der får push', 'Devices that get push');
  String get notifDevicesIntro => _t(
    'Push-notifikationer sendes til disse browsere og telefoner. Priota kan '
        'ikke selv modtage push. Fjern en enhed, du ikke bruger længere.',
    'Push notifications go to these browsers and phones. Priota can\'t '
        'receive push itself. Remove a device you no longer use.',
  );
  String get notifDevicesEmpty => _t(
    'Ingen enheder får push-notifikationer.',
    'No devices get push notifications.',
  );
  String get notifDeviceBrowser => _t('Browser', 'Browser');
  String get notifDeviceIphone =>
      _t('Theta-appen på iPhone', 'The Theta app on iPhone');
  String get notifDeviceAndroid =>
      _t('Theta-appen på Android', 'The Theta app on Android');
  String get notifDeviceApp => _t('Theta-appen', 'The Theta app');
  String get notifDeviceCalls => _t('Opkald på iPhone', 'Calls on iPhone');
  String get notifDeviceFailing => _t(
    'De seneste push kunne ikke leveres.',
    'The latest push could not be delivered.',
  );
  String get notifDeviceRemove => _t('Fjern enhed', 'Remove device');
  String notifDeviceAdded(String date) => _t('Tilføjet $date', 'Added $date');

  String get openOnWeb => _t('Åbn på theta.dk', 'Open on theta.dk');

  /// Privatliv: the people the viewer has blocked (`GET /me/blocks`); Theta's
  /// web has no list of them.
  String get privacyBlockedHeading =>
      _t('Blokerede personer', 'Blocked people');
  String get privacyBlockedIntro => _t(
    'Folk, du har blokeret, kan ikke skrive til dig. Fjerner du blokeringen, '
        'kan de igen.',
    'People you have blocked can\'t message you. Unblock them and they can '
        'again.',
  );
  String get privacyBlockedEmpty =>
      _t('Du har ikke blokeret nogen.', 'You haven\'t blocked anyone.');

  /// The data export, saved on this computer.
  String privacyExportSaved(String path) =>
      _t('Gemt i $path', 'Saved to $path');

  /// MitID and organisation sign-ins run on theta.dk in the browser.
  String get verifOpensInBrowser => _t(
    'Bekræftelsen sker på theta.dk i din browser. Kom tilbage hertil, når du '
        'er færdig, og opdatér siden.',
    'Confirmation happens on theta.dk in your browser. Come back here when '
        'you\'re done and refresh the page.',
  );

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
