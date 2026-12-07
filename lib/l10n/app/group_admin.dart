// Texts only Priota has, for the group administration pages
// (lib/features/group_admin/). Theta's own texts come from lib/l10n/theta/.
//
// The Messenger import's texts are Theta's (next-app/experiments/
// messenger-import/messages.ts, AGPL-3.0, © Os & Data FMBA), which the i18n
// import does not cover yet: they live here until it does (see
// docs/dev/requests/group_admin.md). Upstream gives `kl` the Danish texts.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class GroupAdminAppMessages {
  const GroupAdminAppMessages._({
    required this.noAccess,
    required this.goToGroup,
    required this.removeCover,
    required this.coverSaved,
    required this.coverFailed,
    required this.setPin,
    required this.pinDialogTitle,
    required this.area,
    required this.csvSaved,
    required this.csvFailed,
    required this.openInBrowser,
    required this.messengerHeading,
    required this.messengerNotAvailable,
    required this.messengerOnlyAdmins,
    required this.messengerChatTitle,
    required this.messengerChatIntro,
    required this.messengerOpenChat,
    required this.messengerCreateChat,
    required this.messengerCommitting,
    required this.messengerFailedTitle,
    required this.messengerDiscard,
    required this.messengerDoneTitle,
    required this.messengerDoneSummary,
    required this.messengerNamesTitle,
    required this.messengerUndo,
    required this.messengerUndoTitle,
    required this.messengerUndoBody,
    required this.messengerUndone,
    required this.messengerSomethingWrong,
    required this.messengerWizardOnWeb,
    required this.messengerDraft,
  });

  /// The page is reached by URL, but the viewer may not administer the group.
  final String noAccess;
  final String goToGroup;
  final String removeCover;
  final String coverSaved;
  final String coverFailed;
  final String setPin;
  final String pinDialogTitle;
  final String Function(String token) area;
  final String csvSaved;
  final String csvFailed;
  final String openInBrowser;

  final String messengerHeading;
  final String messengerNotAvailable;
  final String messengerOnlyAdmins;
  final String messengerChatTitle;
  final String messengerChatIntro;
  final String messengerOpenChat;
  final String messengerCreateChat;
  final String messengerCommitting;
  final String messengerFailedTitle;
  final String messengerDiscard;
  final String Function(String title) messengerDoneTitle;
  final String Function(num n, String date) messengerDoneSummary;
  final String messengerNamesTitle;
  final String messengerUndo;
  final String messengerUndoTitle;
  final String messengerUndoBody;
  final String Function(String title) messengerUndone;
  final String messengerSomethingWrong;

  /// Priota does not port the import wizard (reading a Facebook export);
  /// it says where to do it instead.
  final String messengerWizardOnWeb;
  final String Function(String title) messengerDraft;

  static final da = GroupAdminAppMessages._(
    noAccess: 'Du har ikke adgang til at administrere denne gruppe.',
    goToGroup: 'Gå til gruppen',
    removeCover: 'Fjern coverbillede',
    coverSaved: 'Coverbilledet er gemt',
    coverFailed: 'Coverbilledet kunne ikke gemmes',
    setPin: 'Sæt en nål på kortet',
    pinDialogTitle: 'Klik på kortet for at sætte nålen',
    area: (token) => 'Område: ${token.replaceFirst(':', ' ')}',
    csvSaved: 'Medlemslisten er gemt',
    csvFailed: 'Medlemslisten kunne ikke hentes',
    openInBrowser: 'Åbn i browseren',
    messengerHeading: 'Messenger-import',
    messengerNotAvailable:
        'Messenger-import er ikke slået til for denne gruppe.',
    messengerOnlyAdmins:
        'Kun gruppens administratorer kan importere en Messenger-chat.',
    messengerChatTitle: 'Gruppechat',
    messengerChatIntro:
        'Gruppens egen samtale, hvor alle medlemmer er med. Så længe ingen har skrevet i den, kan du hente en gruppechat fra Messenger ind i den.',
    messengerOpenChat: 'Åbn gruppechatten',
    messengerCreateChat: 'Opret gruppechat',
    messengerCommitting: 'Importerer … det kan tage et minuts tid.',
    messengerFailedTitle: 'Importen fejlede',
    messengerDiscard: 'Kassér',
    messengerDoneTitle: (title) => '"$title" er importeret',
    messengerDoneSummary: (n, date) => '$n beskeder kom i gruppechatten $date.',
    messengerNamesTitle: 'Navne fra Messenger',
    messengerUndo: 'Fortryd importen',
    messengerUndoTitle: 'Fortryd importen?',
    messengerUndoBody:
        'Alle de importerede beskeder, billeder og reaktioner fjernes fra gruppechatten. Beskeder skrevet siden bliver.',
    messengerUndone: (title) => 'Importen af "$title" er fortrudt.',
    messengerSomethingWrong: 'Noget gik galt. Prøv igen.',
    messengerWizardOnWeb:
        'En ny import (at vælge din Messenger-eksport og koble navnene) laves på Thetas hjemmeside.',
    messengerDraft: (title) => 'En import af "$title" er i gang.',
  );

  static final en = GroupAdminAppMessages._(
    noAccess: 'You do not have access to administer this group.',
    goToGroup: 'Go to the group',
    removeCover: 'Remove cover photo',
    coverSaved: 'The cover photo was saved',
    coverFailed: 'The cover photo could not be saved',
    setPin: 'Place a pin on the map',
    pinDialogTitle: 'Click the map to place the pin',
    area: (token) => 'Area: ${token.replaceFirst(':', ' ')}',
    csvSaved: 'The member list was saved',
    csvFailed: 'The member list could not be fetched',
    openInBrowser: 'Open in the browser',
    messengerHeading: 'Messenger import',
    messengerNotAvailable:
        'Messenger import is not switched on for this group.',
    messengerOnlyAdmins: "Only the group's admins can import a Messenger chat.",
    messengerChatTitle: 'Group chat',
    messengerChatIntro:
        "The group's own conversation, with every member in it. As long as nobody has written in it, you can bring a group chat from Messenger into it.",
    messengerOpenChat: 'Open the group chat',
    messengerCreateChat: 'Create group chat',
    messengerCommitting: 'Importing … it can take a minute.',
    messengerFailedTitle: 'The import failed',
    messengerDiscard: 'Discard',
    messengerDoneTitle: (title) => '"$title" has been imported',
    messengerDoneSummary: (n, date) =>
        '$n messages came into the group chat $date.',
    messengerNamesTitle: 'Names from Messenger',
    messengerUndo: 'Undo the import',
    messengerUndoTitle: 'Undo the import?',
    messengerUndoBody:
        'All the imported messages, photos and reactions leave the group chat. Messages written since stay.',
    messengerUndone: (title) => 'The import of "$title" has been undone.',
    messengerSomethingWrong: 'Something went wrong. Try again.',
    messengerWizardOnWeb:
        "A new import (choosing your Messenger export and matching the names) is made on Theta's website.",
    messengerDraft: (title) => 'An import of "$title" is under way.',
  );

  /// Greenlandic is not translated yet: Danish, as upstream does for `kl`.
  static final kl = da;

  static GroupAdminAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static GroupAdminAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}
