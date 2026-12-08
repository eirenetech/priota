// Priota-only texts for the studio shell of the glass and paper skins (side
// menu, top bar) and the skin catalog. Theta's own words come from
// lib/l10n/theta/ (CSiteHeaderMessages, …) and the skin picker's from
// lib/l10n/app/skins.dart. `kl` is Danish until a translator has read it.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class StudioAppMessages {
  const StudioAppMessages._({
    required this.groupShortcuts,
    required this.allMyGroups,
    required this.brandHome,
    required this.shortcutMac,
    required this.shortcutOther,
    required this.searchShortcut,
    required this.backToCatalog,
    required this.catalogEmpty,
    required this.installing,
    required this.installedReady,
  });

  /// The side menu's heading over the group shortcuts.
  final String groupShortcuts;

  /// The side menu's link to `/grupper/mine`.
  final String allMyGroups;

  /// The brand in the side menu and top bar, read by screen readers.
  final String brandHome;

  /// The search field's keyboard hint on macOS.
  final String shortcutMac;

  /// The search field's keyboard hint elsewhere.
  final String shortcutOther;

  /// The search field's tooltip, with the shortcut.
  final String Function(String shortcut) searchShortcut;

  /// Back from a catalog skin's preview to the list.
  final String backToCatalog;
  final String catalogEmpty;

  /// The install button while it downloads.
  final String installing;

  /// Under an installed catalog skin's preview.
  final String installedReady;

  static const da = StudioAppMessages._(
    groupShortcuts: 'Gruppegenveje',
    allMyGroups: 'Alle mine grupper',
    brandHome: 'Priota, gå til feed',
    shortcutMac: '⌘ K',
    shortcutOther: 'Ctrl K',
    searchShortcut: _daSearchShortcut,
    backToCatalog: 'Til kataloget',
    catalogEmpty: 'Der er endnu ingen skins i kataloget.',
    installing: 'Henter …',
    installedReady: 'Hentet og klar til brug.',
  );

  static const en = StudioAppMessages._(
    groupShortcuts: 'Group shortcuts',
    allMyGroups: 'All my groups',
    brandHome: 'Priota, go to the feed',
    shortcutMac: '⌘ K',
    shortcutOther: 'Ctrl K',
    searchShortcut: _enSearchShortcut,
    backToCatalog: 'Back to the catalogue',
    catalogEmpty: 'There are no skins in the catalogue yet.',
    installing: 'Getting …',
    installedReady: 'Installed and ready to use.',
  );

  static const kl = da;

  static StudioAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static StudioAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}

String _daSearchShortcut(String shortcut) => 'Søg ($shortcut)';
String _enSearchShortcut(String shortcut) => 'Search ($shortcut)';
