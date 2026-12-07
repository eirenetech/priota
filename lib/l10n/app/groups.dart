// Priota-only texts for the groups area (things Theta's web says with an
// icon, a layout or a browser feature, which a Flutter screen must say in
// words). Theta's own texts are in lib/l10n/theta/.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class GroupsAppMessages {
  const GroupsAppMessages._({
    required this.emailAddress,
    required this.moreActions,
    required this.notifications,
    required this.favourite,
    required this.unfavourite,
    required this.writePost,
    required this.mapAttribution,
    required this.zoomIn,
    required this.zoomOut,
    required this.openDirections,
  });

  final String emailAddress;
  final String moreActions;
  final String notifications;
  final String favourite;
  final String unfavourite;
  final String writePost;
  final String mapAttribution;
  final String zoomIn;
  final String zoomOut;
  final String openDirections;

  static const da = GroupsAppMessages._(
    emailAddress: 'E-mailadresse',
    moreActions: 'Flere handlinger',
    notifications: 'Notifikationer',
    favourite: 'Føj til favoritter',
    unfavourite: 'Fjern fra favoritter',
    writePost: 'Skriv et opslag',
    mapAttribution: '© OpenStreetMap',
    zoomIn: 'Zoom ind',
    zoomOut: 'Zoom ud',
    openDirections: 'Vis rute',
  );

  static const en = GroupsAppMessages._(
    emailAddress: 'Email address',
    moreActions: 'More actions',
    notifications: 'Notifications',
    favourite: 'Add to favourites',
    unfavourite: 'Remove from favourites',
    writePost: 'Write a post',
    mapAttribution: '© OpenStreetMap',
    zoomIn: 'Zoom in',
    zoomOut: 'Zoom out',
    openDirections: 'Show route',
  );

  // Greenlandic not translated yet: Danish, as Theta does for pending texts.
  static const kl = da;

  static GroupsAppMessages forLocale(AppLocale l) => switch (l) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static GroupsAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
