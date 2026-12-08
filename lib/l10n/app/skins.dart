// Priota-only texts for skins (Indstillinger → Udseende, the brand).
// `kl` is Danish until a translator has read it.

import 'package:material_ui/material_ui.dart';

import '../l10n.dart';

class SkinsAppMessages {
  const SkinsAppMessages._({
    required this.heading,
    required this.intro,
    required this.classicName,
    required this.classicDescription,
    required this.futuristicName,
    required this.futuristicDescription,
    required this.cartoonName,
    required this.cartoonDescription,
    required this.selected,
    required this.choose,
    required this.openCatalog,
    required this.catalogTitle,
    required this.catalogIntro,
    required this.preview,
    required this.install,
    required this.installed,
    required this.useSkin,
    required this.remove,
    required this.catalogFailed,
    required this.installFailed,
    required this.brandSubtitle,
    required this.highContrastNote,
  });

  final String heading;
  final String intro;
  final String classicName;
  final String classicDescription;
  final String futuristicName;
  final String futuristicDescription;
  final String cartoonName;
  final String cartoonDescription;
  final String selected;
  final String choose;
  final String openCatalog;
  final String catalogTitle;
  final String catalogIntro;
  final String preview;
  final String install;
  final String installed;
  final String useSkin;
  final String remove;
  final String catalogFailed;
  final String installFailed;

  /// Under the wordmark: what Priota is.
  final String brandSubtitle;

  /// Under the skins when high contrast is on.
  final String highContrastNote;

  static const da = SkinsAppMessages._(
    heading: 'Tema',
    intro: 'Vælg hvordan Priota ser ud på denne enhed.',
    classicName: 'Klassisk',
    classicDescription: 'Rolige, enkle flader som altid',
    futuristicName: 'Futuristisk glas',
    futuristicDescription: 'Neonlys og transparente flader',
    cartoonName: 'Tegneserie med papirklip',
    cartoonDescription: 'Papirlapper, tape og varme farver',
    selected: 'Valgt',
    choose: 'Vælg',
    openCatalog: 'Åbn skinkatalog',
    catalogTitle: 'Skinkatalog',
    catalogIntro: 'Flere farver på glas og papir.',
    preview: 'Forhåndsvis',
    install: 'Hent',
    installed: 'Hentet',
    useSkin: 'Brug dette tema',
    remove: 'Fjern',
    catalogFailed: 'Kataloget kunne ikke hentes. Prøv igen.',
    installFailed: 'Temaet kunne ikke hentes.',
    brandSubtitle: 'Klient til Theta',
    highContrastNote: 'Høj kontrast er slået til, så glas og papir vises som rolige, ensfarvede flader.',
  );

  static const en = SkinsAppMessages._(
    heading: 'Theme',
    intro: 'Choose how Priota looks on this device.',
    classicName: 'Classic',
    classicDescription: 'Calm, simple surfaces as always',
    futuristicName: 'Futuristic glass',
    futuristicDescription: 'Neon light and translucent surfaces',
    cartoonName: 'Cartoon paper cut-outs',
    cartoonDescription: 'Paper scraps, tape and warm colours',
    selected: 'Selected',
    choose: 'Choose',
    openCatalog: 'Open skin catalogue',
    catalogTitle: 'Skin catalogue',
    catalogIntro: 'More colours of glass and paper.',
    preview: 'Preview',
    install: 'Get',
    installed: 'Installed',
    useSkin: 'Use this theme',
    remove: 'Remove',
    catalogFailed: 'The catalogue could not be loaded. Try again.',
    installFailed: 'The theme could not be installed.',
    brandSubtitle: 'A client for Theta',
    highContrastNote:
        'High contrast is on, so glass and paper show as calm, solid surfaces.',
  );

  static const kl = da;

  static SkinsAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static SkinsAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
