// Priota-only texts of the feed, posts and groups in the studio skins
// (Futuristisk, Tegneserie): the prototype's featured event, section
// headings and side column (Design/lib/feed.dart). Theta has no such words.
// `kl` is Danish until a translator has read it.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class SkinsFeedMessages {
  const SkinsFeedMessages._({
    required this.featuredEvent,
    required this.seeEvent,
    required this.fromYourGroups,
    required this.onTheCalendar,
    required this.allEvents,
    required this.groupsToExplore,
    required this.findGroups,
    required this.newPost,
    required this.chooseGroup,
  });

  /// The label on the featured event card.
  final String featuredEvent;

  /// Its button.
  final String seeEvent;

  /// The heading above the posts of the feed.
  final String fromYourGroups;

  /// The side column's events panel.
  final String onTheCalendar;
  final String allEvents;

  /// The side column's groups panel.
  final String groupsToExplore;
  final String findGroups;

  /// The feed's write button, and the dialog that asks where.
  final String newPost;
  final String chooseGroup;

  static const da = SkinsFeedMessages._(
    featuredEvent: 'Fremhævet begivenhed',
    seeEvent: 'Se begivenhed',
    fromYourGroups: 'Fra dine grupper',
    onTheCalendar: 'På kalenderen',
    allEvents: 'Alle begivenheder',
    groupsToExplore: 'Fællesskaber at udforske',
    findGroups: 'Find grupper',
    newPost: 'Nyt opslag',
    chooseGroup: 'Hvilken gruppe vil du skrive i?',
  );

  static const en = SkinsFeedMessages._(
    featuredEvent: 'Featured event',
    seeEvent: 'See event',
    fromYourGroups: 'From your groups',
    onTheCalendar: 'On the calendar',
    allEvents: 'All events',
    groupsToExplore: 'Communities to explore',
    findGroups: 'Find groups',
    newPost: 'New post',
    chooseGroup: 'Which group do you want to post in?',
  );

  static const kl = da;

  static SkinsFeedMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static SkinsFeedMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
