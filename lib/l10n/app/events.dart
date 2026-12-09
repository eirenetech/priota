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
    required this.scopeNear,
    required this.scopeMine,
    required this.scopeAttending,
    required this.scopeAll,
    required this.nearCaption,
    required this.nearAreaPrompt,
    required this.noneNear,
    required this.noneMine,
    required this.noneAttending,
    required this.seeAll,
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

  /// The list's filters (Theta's `GET /events` has none for place; Priota
  /// measures from the profile's area, lib/features/events/nearby.dart).
  final String scopeNear;
  final String scopeMine;
  final String scopeAttending;
  final String scopeAll;

  /// Under the filters with "Nær dig": what it covers.
  final String Function(int km, String area) nearCaption;

  /// "Nær dig" without an area on the profile.
  final String nearAreaPrompt;

  /// The empty lists of each filter.
  final String Function(int km) noneNear;
  final String noneMine;
  final String noneAttending;

  /// Switches an empty filtered list to "Hele landet".
  final String seeAll;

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
    scopeNear: 'Nær dig',
    scopeMine: 'Mine grupper',
    scopeAttending: 'Jeg deltager',
    scopeAll: 'Hele landet',
    nearCaption: (km, area) =>
        'Inden for $km km af $area, og alt i dine grupper.',
    nearAreaPrompt:
        'Vælg dit område på din profil for at se begivenheder nær dig. '
        'Indtil da ser du hele landet.',
    noneNear: (km) => 'Ingen begivenheder inden for $km km af dit område.',
    noneMine: 'Ingen begivenheder i dine grupper.',
    noneAttending: 'Du har ikke sagt ja eller måske til nogen begivenheder.',
    seeAll: 'Se hele landet',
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
    scopeNear: 'Near you',
    scopeMine: 'My groups',
    scopeAttending: 'I\'m going',
    scopeAll: 'All of Denmark',
    nearCaption: (km, area) =>
        'Within $km km of $area, and everything in your groups.',
    nearAreaPrompt:
        'Choose your area on your profile to see events near you. '
        'Until then you see all of Denmark.',
    noneNear: (km) => 'No events within $km km of your area.',
    noneMine: 'No events in your groups.',
    noneAttending: 'You haven\'t said going or maybe to any events.',
    seeAll: 'See all of Denmark',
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
