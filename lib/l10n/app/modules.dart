// Priota-only texts for the modules (lib/modules/): the settings page
// "Moduler" and the modules themselves (read-aloud for now). Theta has no
// modules, so every text here is Priota's own.
//
// Each text is one getter: `_t(da, en)` or `_t(da, en, kl)`. Without `kl`
// the Danish text is shown in Greenlandic, as Theta does for unreviewed keys.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class ModulesMessages {
  const ModulesMessages._(this.locale);

  final AppLocale locale;

  static const da = ModulesMessages._(AppLocale.da);
  static const en = ModulesMessages._(AppLocale.en);
  static const kl = ModulesMessages._(AppLocale.kl);

  static ModulesMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static ModulesMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));

  String _t(String da, String en, [String? kl]) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl ?? da,
  };

  // ---- /indstillinger/moduler ----

  String get title => _t('Moduler', 'Modules');
  String get intro => _t(
    'Moduler er ekstra funktioner, du selv slår til. De gemmes på denne '
        'enhed. Eksperimentelle moduler er slået fra fra start og kan '
        'opføre sig uventet.',
    'Modules are extra features you switch on yourself. The choice is kept '
        'on this device. Experimental modules start switched off and may '
        'behave unexpectedly.',
  );
  String get none =>
      _t('Der er ingen moduler endnu.', 'There are no modules yet.');
  String get experimental => _t('Eksperimentel', 'Experimental');
  String get checking =>
      _t('Undersøger, om det virker her …', 'Checking whether it works here …');
  String get worksOnComputer =>
      _t('Virker på denne computer', 'Works on this computer');
  String get worksOnDevice =>
      _t('Virker på denne enhed', 'Works on this device');
  String get notOnDevice => _t('Ikke på denne enhed', 'Not on this device');
  String switchLabel(String module) =>
      _t('Slå $module til eller fra', 'Switch $module on or off');

  // ---- read-aloud (oplæsning) ----

  String get readAloudName => _t('Oplæsning', 'Read aloud');
  String get readAloudDescription => _t(
    'Læser opslag og kommentarer højt med computerens egen talesyntese. '
        'Vælg "Læs op" i et opslags eller en kommentars "…"-menu. Teksten '
        'bliver på computeren.',
    'Reads posts and comments aloud with the computer\'s own speech '
        'synthesis. Choose "Read aloud" in the "…" menu of a post or a '
        'comment. The text stays on the computer.',
  );
  String get readAloud => _t('Læs op', 'Read aloud');
  String get stopReading => _t('Stop oplæsning', 'Stop reading');
  String get readingNow => _t('Læser op …', 'Reading aloud …');
  String get stop => _t('Stop', 'Stop');
  String get readAloudFailed =>
      _t('Oplæsningen kunne ikke starte.', 'Reading aloud could not start.');
  String get readAloudNotOnPhones => _t(
    'Ikke på telefoner endnu: kun Linux og macOS.',
    'Not on phones yet: only Linux and macOS.',
  );
  String get readAloudInstallLinux => _t(
    'Installér speech-dispatcher (spd-say) eller espeak-ng for at bruge '
        'oplæsning.',
    'Install speech-dispatcher (spd-say) or espeak-ng to use read-aloud.',
  );
  String get readAloudMissingMac =>
      _t('Kommandoen say blev ikke fundet.', 'The say command was not found.');
  String readAloudEngine(String engine) =>
      _t('Talesyntese: $engine', 'Speech synthesis: $engine');
  String readAloudEngineWithVoice(String engine, String voice) => _t(
    'Talesyntese: $engine, stemmen $voice',
    'Speech synthesis: $engine, the voice $voice',
  );
  String get readAloudTry => _t('Prøv oplæsning', 'Try read-aloud');
  String get readAloudSample => _t(
    'Hej. Sådan lyder oplæsning i Priota.',
    'Hello. This is how read-aloud sounds in Priota.',
  );
}
