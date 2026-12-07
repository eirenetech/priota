// Priota-only texts for the account area: signing in, signing up,
// onboarding and invitations. Theta's own texts come from lib/l10n/theta/.
//
// The Messenger claim texts are Theta's (next-app/experiments/messenger-
// import/messages.ts, AGPL-3.0, © Os & Data FMBA): that experiment's module
// is not in the import, so its few lines are copied here. Upstream gives
// Greenlandic the Danish side (`kl: da`), as here.

import 'package:flutter/widgets.dart';

import 'package:priota/l10n/l10n.dart';

class AccountTexts {
  const AccountTexts._({
    required this.productName,
    required this.unofficialClient,
    required this.useAccountFrom,
    required this.mitidInBrowser,
    required this.mitidOpenBrowser,
    required this.mitidCheckAgain,
    required this.mitidNotYet,
    required this.mitidOpened,
    required this.claimTitle,
    required this.claimBody,
    required this.claimButton,
    required this.claimGone,
    required this.claimGoneHint,
    required this.goToMessages,
  });

  /// The app's name, over the login.
  final String productName;

  /// Under the login: what Priota is.
  final String unofficialClient;

  /// "Use your account from {host}."
  final String Function(String host) useAccountFrom;

  /// /verificer: MitID needs the website, in the browser.
  final String mitidInBrowser;
  final String mitidOpenBrowser;
  final String mitidCheckAgain;
  final String mitidNotYet;
  final String mitidOpened;

  final String Function(String group) claimTitle;
  final String Function(String name, num n) claimBody;
  final String claimButton;
  final String claimGone;
  final String claimGoneHint;
  final String goToMessages;

  static const da = AccountTexts._(
    productName: 'Priota',
    unofficialClient:
        'Priota er en uofficiel klient til Theta. Den er ikke lavet af Os & Data.',
    useAccountFrom: _daUseAccountFrom,
    mitidInBrowser:
        'MitID kører på Thetas hjemmeside. Vi åbner den i din browser: log ind dér med den samme konto, bekræft med MitID, og kom så tilbage hertil.',
    mitidOpenBrowser: 'Åbn MitID i browseren',
    mitidCheckAgain: 'Jeg er færdig: tjek igen',
    mitidNotYet: 'Du er ikke verificeret endnu.',
    mitidOpened: 'MitID er åbnet i din browser.',
    claimTitle: _daClaimTitle,
    claimBody: _daClaimBody,
    claimButton: 'Bliv medlem og få beskederne',
    claimGone: 'Linket er allerede brugt, eller importen er fortrudt.',
    claimGoneHint:
        'Har du selv brugt det, ligger gruppens chat under dine beskeder. Ellers så bed den, der sendte dig linket, om et nyt.',
    goToMessages: 'Gå til dine beskeder',
  );

  static const en = AccountTexts._(
    productName: 'Priota',
    unofficialClient:
        'Priota is an unofficial client for Theta. It is not made by Os & Data.',
    useAccountFrom: _enUseAccountFrom,
    mitidInBrowser:
        "MitID runs on Theta's website. We open it in your browser: sign in there with the same account, confirm with MitID, then come back here.",
    mitidOpenBrowser: 'Open MitID in the browser',
    mitidCheckAgain: "I'm done: check again",
    mitidNotYet: "You're not verified yet.",
    mitidOpened: 'MitID has opened in your browser.',
    claimTitle: _enClaimTitle,
    claimBody: _enClaimBody,
    claimButton: 'Join and get the messages',
    claimGone: 'The link has already been used, or the import was undone.',
    claimGoneHint:
        "If you used it yourself, the group's chat is in your messages. Otherwise, ask whoever sent you the link for a new one.",
    goToMessages: 'Go to your messages',
  );

  /// Greenlandic not written yet: Danish, as Theta shows untranslated text.
  static const kl = da;

  static AccountTexts forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static AccountTexts of(BuildContext context) =>
      forLocale(appLocaleOf(context));
}

String _daUseAccountFrom(String host) => 'Brug din konto fra $host.';
String _enUseAccountFrom(String host) => 'Use your account from $host.';

String _daClaimTitle(String group) => 'Du er inviteret til $group';
String _enClaimTitle(String group) => "You're invited to $group";

String _daClaimBody(String name, num n) =>
    '${n == 1 ? 'Beskeden' : 'De $n beskeder'} fra "$name" i gruppens Messenger-chat bliver dine, og du bliver medlem af gruppen.';
String _enClaimBody(String name, num n) =>
    '${n == 1 ? 'The message' : 'The $n messages'} from "$name" in the group\'s Messenger chat become yours, and you become a member of the group.';
