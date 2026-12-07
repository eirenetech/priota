// Priota-only texts for the posts area (Theta's own are in lib/l10n/theta/).
// `kl` is Danish until a translator has read it.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class PostsAppMessages {
  const PostsAppMessages._({
    required this.openInBrowser,
    required this.openExternally,
    required this.refresh,
    required this.moreComments,
  });

  /// App-bar button that opens the post on the web.
  final String openInBrowser;

  /// A video that cannot play inside the app (Linux) opens in the browser
  /// or the system's player.
  final String openExternally;

  final String refresh;

  /// "Load more" under the top-level comments when the count is unknown.
  final String moreComments;

  static const da = PostsAppMessages._(
    openInBrowser: 'Åbn i browseren',
    openExternally: 'Åbn udenfor appen',
    refresh: 'Opdatér',
    moreComments: 'Vis flere kommentarer',
  );

  static const en = PostsAppMessages._(
    openInBrowser: 'Open in browser',
    openExternally: 'Open outside the app',
    refresh: 'Refresh',
    moreComments: 'Show more comments',
  );

  static const kl = da;

  static PostsAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static PostsAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
