// Priota's own texts for the events area: what Theta's web has no words for
// because it does it differently (a native date picker, a saved .ics file,
// map tiles credited in the app). Theta's own texts are in lib/l10n/theta/.
// `kl` is the Danish text until a translator has been over it.

import 'package:flutter/widgets.dart';

import 'package:priota/l10n/l10n.dart';

class AppEventsMessages {
  const AppEventsMessages._({
    required this.mapAttribution,
    required this.pickDate,
    required this.pickTime,
    required this.endDate,
    required this.calendarSaved,
    required this.openInBrowser,
    required this.removeCover,
    required this.attachImage,
    required this.removeAttachment,
    required this.moreActions,
    required this.dateOf,
  });

  /// The tile provider's credit under every map (OSM's licence asks for it).
  final String mapAttribution;

  /// A date field with no date yet.
  final String pickDate;

  /// A time field with no time yet.
  final String pickTime;

  /// The end's own date, shown with "Slutter en anden dag".
  final String endDate;

  /// The .ics file was written where the person chose.
  final String calendarSaved;

  /// Opens the page on the web (a link the app has no screen for).
  final String openInBrowser;

  /// Takes the chosen, not yet saved cover away again.
  final String removeCover;

  /// The discussion composer's picture button.
  final String attachImage;

  /// Takes a picked picture off the post before it is sent.
  final String removeAttachment;

  /// The app bar's overflow menu.
  final String moreActions;

  /// A date field's accessible name with its value: "Dato: 4. dec. 2026".
  final String Function(String label, String value) dateOf;

  static final da = AppEventsMessages._(
    mapAttribution: '© OpenStreetMap-bidragydere',
    pickDate: 'Vælg dato',
    pickTime: 'Vælg tidspunkt',
    endDate: 'Slutdato',
    calendarSaved: 'Kalenderfilen er gemt.',
    openInBrowser: 'Åbn i browseren',
    removeCover: 'Fjern coverbillede',
    attachImage: 'Tilføj billede',
    removeAttachment: 'Fjern vedhæftning',
    moreActions: 'Flere handlinger',
    dateOf: (label, value) => '$label: $value',
  );

  static final en = AppEventsMessages._(
    mapAttribution: '© OpenStreetMap contributors',
    pickDate: 'Choose a date',
    pickTime: 'Choose a time',
    endDate: 'End date',
    calendarSaved: 'The calendar file is saved.',
    openInBrowser: 'Open in the browser',
    removeCover: 'Remove cover image',
    attachImage: 'Add a picture',
    removeAttachment: 'Remove attachment',
    moreActions: 'More actions',
    dateOf: (label, value) => '$label: $value',
  );

  static final kl = da;

  static AppEventsMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static AppEventsMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
