// Texts for the feed area that are not in lib/l10n/theta/: the news
// experiment's own module (next-app/experiments/news/messages.ts, osogdata/
// theta, AGPL-3.0, (c) Os & Data FMBA), which Theta keeps outside
// lib/i18n/messages and the importer therefore does not bring over.
// Greenlandic keys Theta marks `klPending` are shown in Danish, as upstream.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class NewsMessages {
  const NewsMessages._({
    required this.tabsLabel,
    required this.groupsTab,
    required this.newsTab,
    required this.chipsLabel,
    required this.denmark,
    required this.all,
    required this.greenland,
    required this.and,
    required this.settings,
    required this.settingsTitle,
    required this.myKommuner,
    required this.myKommunerHint,
    required this.noKommuner,
    required this.addKommune,
    required this.removeKommune,
    required this.outlets,
    required this.national,
    required this.police,
    required this.local,
    required this.pickKommune,
    required this.hidePickKommune,
    required this.pickKommuneButton,
    required this.empty,
    required this.allMuted,
    required this.loadFailed,
    required this.updatedAt,
    required this.newsLabel,
    required this.shareInGroup,
    required this.fewerFrom,
    required this.shareIntro,
    required this.loadingGroups,
    required this.noGroups,
    required this.noPostableGroups,
  });

  final String tabsLabel;
  final String groupsTab;
  final String newsTab;
  final String chipsLabel;
  final String denmark;
  final String all;
  final String greenland;
  final String and;
  final String settings;
  final String settingsTitle;
  final String myKommuner;
  final String myKommunerHint;
  final String noKommuner;
  final String addKommune;
  final String Function(String name) removeKommune;
  final String outlets;
  final String national;
  final String police;
  final String local;
  final String pickKommune;
  final String hidePickKommune;
  final String pickKommuneButton;
  final String empty;
  final String allMuted;
  final String loadFailed;
  final String Function(String time) updatedAt;
  final String newsLabel;
  final String shareInGroup;
  final String Function(String source) fewerFrom;
  final String Function(String source) shareIntro;
  final String loadingGroups;
  final String noGroups;
  final String noPostableGroups;

  static final da = NewsMessages._(
    tabsLabel: 'Feed',
    groupsTab: 'Grupper',
    newsTab: 'Nyheder',
    chipsLabel: 'Vis nyheder fra',
    denmark: 'Danmark',
    all: 'Alle',
    greenland: 'Grønland',
    and: 'og',
    settings: 'Indstillinger',
    settingsTitle: 'Indstil Nyheder',
    myKommuner: 'Mine kommuner',
    myKommunerHint:
        'Lokale nyheder kommer fra politiet, DR og TV 2 i dit område.',
    noKommuner: 'Du har ikke valgt nogen kommune endnu.',
    addKommune: 'Tilføj kommune',
    removeKommune: (name) => 'Fjern $name',
    outlets: 'Medier',
    national: 'Landsdækkende',
    police: 'Politi',
    local: 'Lokale medier',
    pickKommune: 'Vælg din kommune for at få lokale nyheder',
    hidePickKommune: 'Skjul: Vælg din kommune for at få lokale nyheder',
    pickKommuneButton: 'Vælg kommune',
    empty: 'Der er ingen nyheder her lige nu.',
    allMuted:
        'Du har slået alle medier her fra. Du kan slå dem til igen under '
        'Indstillinger.',
    loadFailed: 'Nyhederne kunne ikke hentes. Prøv igen om lidt.',
    updatedAt: (time) => 'Opdateret $time',
    newsLabel: 'nyhed',
    shareInGroup: 'Del i en gruppe',
    fewerFrom: (source) => 'Færre fra $source',
    shareIntro: (source) =>
        'Artiklen fra $source lægges i gruppens skrivefelt, så du kan '
        'skrive, hvorfor du deler den.',
    loadingGroups: 'Henter dine grupper …',
    noGroups:
        'Du er ikke medlem af nogen grupper endnu. Find en gruppe først, så '
        'kan du dele artikler i den.',
    noPostableGroups: 'Du kan ikke skrive opslag i nogen af dine grupper.',
  );

  static final en = NewsMessages._(
    tabsLabel: 'Feed',
    groupsTab: 'Groups',
    newsTab: 'News',
    chipsLabel: 'Show news from',
    denmark: 'Denmark',
    all: 'All',
    greenland: 'Greenland',
    and: 'and',
    settings: 'Settings',
    settingsTitle: 'News settings',
    myKommuner: 'My municipalities',
    myKommunerHint:
        'Local news comes from the police, DR and TV 2 in your area.',
    noKommuner: "You haven't chosen a municipality yet.",
    addKommune: 'Add a municipality',
    removeKommune: (name) => 'Remove $name',
    outlets: 'Outlets',
    national: 'National',
    police: 'Police',
    local: 'Local outlets',
    pickKommune: 'Choose your municipality to get local news',
    hidePickKommune: 'Hide: Choose your municipality to get local news',
    pickKommuneButton: 'Choose municipality',
    empty: "There's no news here right now.",
    allMuted:
        "You've turned off every outlet here. You can turn them back on "
        'under Settings.',
    loadFailed: "The news couldn't be loaded. Try again in a moment.",
    updatedAt: (time) => 'Updated $time',
    newsLabel: 'news',
    shareInGroup: 'Share in a group',
    fewerFrom: (source) => 'Fewer from $source',
    shareIntro: (source) =>
        "The article from $source is put in the group's composer, so you "
        "can write why you're sharing it.",
    loadingGroups: 'Loading your groups…',
    noGroups:
        "You're not in any groups yet. Find a group first, then you can "
        'share articles in it.',
    noPostableGroups: "You can't post in any of your groups.",
  );

  /// Reviewed Greenlandic where Theta has it; the `klPending` keys in Danish.
  static final kl = NewsMessages._(
    tabsLabel: 'Saqqaa',
    groupsTab: 'Eqimattat',
    newsTab: 'Nutaarsiassat',
    chipsLabel: da.chipsLabel,
    denmark: da.denmark,
    all: 'Tamarmik',
    greenland: da.greenland,
    and: da.and,
    settings: 'Inissiiffiit',
    settingsTitle: da.settingsTitle,
    myKommuner: da.myKommuner,
    myKommunerHint: da.myKommunerHint,
    noKommuner: da.noKommuner,
    addKommune: da.addKommune,
    removeKommune: (name) => '$name peeruk',
    outlets: 'Tusagassiuutit',
    national: da.national,
    police: da.police,
    local: da.local,
    pickKommune: da.pickKommune,
    hidePickKommune: da.hidePickKommune,
    pickKommuneButton: da.pickKommuneButton,
    empty: da.empty,
    allMuted: da.allMuted,
    loadFailed: da.loadFailed,
    updatedAt: da.updatedAt,
    newsLabel: 'nutaarsiassaq',
    shareInGroup: 'Eqimattami siammaruk',
    fewerFrom: (source) => '$source: ikinnerusut',
    shareIntro: (source) =>
        'Allaaserisaq ($source) eqimattat allaffissaannut ilineqassaaq, sooq '
        'siammarnerit allassinnaajumallugu.',
    loadingGroups: 'Eqimattatit aaneqarput …',
    noGroups:
        'Suli eqimattanut ilaasortaanngilatit. Eqimattanik siullermik '
        'nassaarigit, taava allaaserisat siammarsinnaavatit.',
    noPostableGroups: da.noPostableGroups,
  );

  static NewsMessages forLocale(AppLocale l) => switch (l) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static NewsMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
