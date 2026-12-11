// Priota-only texts for its own update check (lib/core/update/): the settings
// page "Opdateringer" and the feed's card. Theta has no such thing.
//
// Each text is one getter: `_t(da, en)` or `_t(da, en, kl)`. Without `kl`
// the Danish text is shown in Greenlandic, as Theta does for unreviewed keys.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class UpdatesMessages {
  const UpdatesMessages._(this.locale);

  final AppLocale locale;

  static const da = UpdatesMessages._(AppLocale.da);
  static const en = UpdatesMessages._(AppLocale.en);
  static const kl = UpdatesMessages._(AppLocale.kl);

  static UpdatesMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static UpdatesMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));

  String _t(String da, String en, [String? kl]) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl ?? da,
  };

  // ---- /indstillinger/opdateringer ----

  String get title => _t('Opdateringer', 'Updates');
  String currentVersion(String version) =>
      _t('Du har Priota $version.', 'You have Priota $version.');
  String get autoToggle => _t(
    'Se efter nye versioner automatisk',
    'Check for new versions automatically',
  );
  String get autoExplain => _t(
    'Priota spørger GitHub, hvor appen udgives, højst én gang i døgnet. '
        'Der sendes intet om dig eller din konto, men GitHub kan se din '
        'IP-adresse.',
    'Priota asks GitHub, where the app is published, at most once a day. '
        'Nothing about you or your account is sent, but GitHub can see your '
        'IP address.',
  );
  String get checkNow => _t('Tjek nu', 'Check now');
  String get checking => _t('Tjekker …', 'Checking …');
  String get upToDate =>
      _t('Du har den nyeste version.', 'You have the newest version.');
  String get failed => _t(
    'GitHub kunne ikke nås. Prøv igen senere.',
    'GitHub could not be reached. Try again later.',
  );
  String get notHere => _t(
    'Priota udgives til Linux og Android, så kun dér ser appen efter nye '
        'versioner.',
    'Priota is released for Linux and Android, so only there does the app '
        'check for new versions.',
  );
  String get allReleases => _t('Alle udgivelser', 'All releases');
  String get obtainium => _t(
    'Vil du have opdateringer helt automatisk, så brug Obtainium og tilføj '
        'github.com/eirenetech/priota.',
    'For fully automatic updates, use Obtainium and add '
        'github.com/eirenetech/priota.',
  );

  // ---- a newer version (the feed's card and the settings page) ----

  String ready(String version) =>
      _t('Priota $version er klar', 'Priota $version is ready');
  String youHave(String version) => _t(
    'Du har $version. Hent den nye version for at få det nyeste.',
    'You have $version. Get the new version for the latest changes.',
  );
  String get getUpdate => _t('Hent opdateringen', 'Get the update');
  String get whatsNew => _t('Se hvad der er nyt', 'See what\'s new');
  String get notNow => _t('Ikke nu', 'Not now');
  String get androidHint => _t(
    'APK\'en hentes i browseren. Åbn den bagefter for at opdatere. Du '
        'beholder dit login.',
    'The APK downloads in the browser. Open it afterwards to update. You '
        'stay signed in.',
  );
  String get linuxHint => _t(
    'Udgivelsen viser, hvordan du installerer den. Den nye version '
        'erstatter den gamle.',
    'The release shows how to install it. The new version replaces the '
        'old one.',
  );
}
