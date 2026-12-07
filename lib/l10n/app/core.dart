// Priota-only texts used by the shared code (lib/core, lib/ui, lib/app).
// Theta's own words come from lib/l10n/theta/; these have no upstream
// counterpart. `kl` is Danish until a translator has read it.

import 'package:flutter/widgets.dart';

import '../l10n.dart';

class CoreAppMessages {
  const CoreAppMessages._({
    required this.refresh,
    required this.nothingHereYet,
    required this.cannotReachTheta,
    required this.thetaNotAnswering,
    required this.somethingWentWrongStatus,
    required this.uploadTooSlow,
    required this.uploadFailedStatus,
    required this.noLoginToken,
    required this.signedOutAgain,
    required this.tokenNotSaved,
    required this.goToGroup,
    required this.newCount,
    required this.notesToSelf,
  });

  final String refresh;
  final String nothingHereYet;
  final String cannotReachTheta;
  final String thetaNotAnswering;
  final String Function(int status) somethingWentWrongStatus;
  final String uploadTooSlow;
  final String Function(int status) uploadFailedStatus;
  final String noLoginToken;
  final String signedOutAgain;
  final String tokenNotSaved;
  final String Function(String group) goToGroup;

  /// "3 nye" on a post card: unread comments.
  final String Function(int n) newCount;

  /// The conversation with yourself.
  final String notesToSelf;

  static const da = CoreAppMessages._(
    refresh: 'Opdatér',
    nothingHereYet: 'Her er ingenting endnu.',
    cannotReachTheta: 'Kunne ikke få forbindelse til Theta.',
    thetaNotAnswering: 'Theta svarede ikke. Prøv igen.',
    somethingWentWrongStatus: _daWrong,
    uploadTooSlow: 'Upload tog for lang tid.',
    uploadFailedStatus: _daUpload,
    noLoginToken: 'Serveren sendte ikke et login-token tilbage.',
    signedOutAgain: 'Du er blevet logget ud. Log ind igen.',
    tokenNotSaved:
        'Dit login kunne ikke gemmes i systemets nøglering, så du skal logge ind igen næste gang.',
    goToGroup: _daGoToGroup,
    newCount: _daNew,
    notesToSelf: 'Noter til mig selv',
  );

  static const en = CoreAppMessages._(
    refresh: 'Refresh',
    nothingHereYet: 'Nothing here yet.',
    cannotReachTheta: 'Could not connect to Theta.',
    thetaNotAnswering: 'Theta did not answer. Try again.',
    somethingWentWrongStatus: _enWrong,
    uploadTooSlow: 'The upload took too long.',
    uploadFailedStatus: _enUpload,
    noLoginToken: 'The server did not send a login token back.',
    signedOutAgain: 'You have been signed out. Sign in again.',
    tokenNotSaved:
        "Your sign-in could not be saved in the system keyring, so you'll have to sign in again next time.",
    goToGroup: _enGoToGroup,
    newCount: _enNew,
    notesToSelf: 'Notes to myself',
  );

  static const kl = da;

  static CoreAppMessages forLocale(AppLocale locale) => switch (locale) {
    AppLocale.da => da,
    AppLocale.en => en,
    AppLocale.kl => kl,
  };

  static CoreAppMessages of(BuildContext context) =>
      forLocale(appLocaleOf(context));

  /// Where there is no context (the API client, models).
  static CoreAppMessages get active => forLocale(activeLocale);
}

String _daWrong(int s) => 'Noget gik galt ($s).';
String _enWrong(int s) => 'Something went wrong ($s).';
String _daUpload(int s) => 'Upload fejlede ($s).';
String _enUpload(int s) => 'The upload failed ($s).';
String _daGoToGroup(String g) => 'Gå til $g';
String _enGoToGroup(String g) => 'Go to $g';
String _daNew(int n) => '$n nye';
String _enNew(int n) => '$n new';
