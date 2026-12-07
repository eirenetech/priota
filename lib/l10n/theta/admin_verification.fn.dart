// HAND-WRITTEN Dart ports of the function messages in adminVerification.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Upstream's kl side is still the English draft.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'admin_verification.dart';

typedef AdminVerificationAnnouncedFn = String Function(String date);
typedef AdminVerificationEnforcedFn = String Function(String date);
typedef AdminVerificationUnverifiedFn = String Function(num n);
typedef AdminVerificationAnnounceConfirmBodyFn = String Function(
  num n,
  String date,
);
typedef AdminVerificationAnnounceSentFn = String Function(String when, num n);
typedef AdminVerificationRequestedOnFn = String Function(String when);
typedef AdminVerificationConsentOnFn = String Function(String when);
typedef AdminVerificationDismissConfirmBodyFn = String Function(String name);
typedef AdminVerificationStatusMitidFn = String Function(String when);
typedef AdminVerificationStatusThetaFn = String Function(
  String when,
  String? by,
);
typedef AdminVerificationStatusThetaNoteFn = String Function(String note);
typedef AdminVerificationRevokeConfirmBodyFn = String Function(String name);
typedef AdminVerificationGrantHeadingFn = String Function(String name);
typedef AdminVerificationGrantedFn = String Function(String name);

String _people(num n) => n == 1 ? '1 person' : '$n people';
String _personer(num n) => n == 1 ? '1 person' : '$n personer';

// ---- adminVerification.announced ----
String _daAnnounced(String date) =>
    'Verificering bliver obligatorisk den $date.';
String _enAnnounced(String date) => 'Verification becomes mandatory on $date.';
String _klAnnounced(String date) => _enAnnounced(date);

// ---- adminVerification.enforced ----
String _daEnforced(String date) =>
    'Verificering har været obligatorisk siden den $date.';
String _enEnforced(String date) =>
    'Verification has been mandatory since $date.';
String _klEnforced(String date) => _enEnforced(date);

// ---- adminVerification.unverified ----
String _daUnverified(num n) => n == 1
    ? '1 aktiv konto er ikke verificeret.'
    : '$n aktive konti er ikke verificeret.';
String _enUnverified(num n) => n == 1
    ? '1 active account is not verified.'
    : '$n active accounts are not verified.';
String _klUnverified(num n) => _enUnverified(n);

// ---- adminVerification.announceConfirmBody ----
String _daAnnounceConfirmBody(num n, String date) =>
    '${_personer(n)} får en mail om, at verificering bliver obligatorisk den $date. Det kan ikke fortrydes, og varslet kan kun sendes én gang for datoen.';
String _enAnnounceConfirmBody(num n, String date) =>
    '${_people(n)} will get an email saying verification becomes mandatory on $date. This cannot be undone, and the announcement can only be sent once for the date.';
String _klAnnounceConfirmBody(num n, String date) =>
    _enAnnounceConfirmBody(n, date);

// ---- adminVerification.announceSent ----
String _daAnnounceSent(String when, num n) =>
    'Varslet blev sendt $when til ${_personer(n)}.';
String _enAnnounceSent(String when, num n) =>
    'The announcement was sent $when to ${_people(n)}.';
String _klAnnounceSent(String when, num n) => _enAnnounceSent(when, n);

// ---- adminVerification.requestedOn ----
String _daRequestedOn(String when) => 'Anmodet $when';
String _enRequestedOn(String when) => 'Requested $when';
String _klRequestedOn(String when) => _enRequestedOn(when);

// ---- adminVerification.consentOn ----
String _daConsentOn(String when) => 'Samtykke til CPR givet $when';
String _enConsentOn(String when) => 'Consent to CPR given $when';
String _klConsentOn(String when) => _enConsentOn(when);

// ---- adminVerification.dismissConfirmBody ----
String _daDismissConfirmBody(String name) =>
    '$name får ikke besked. Personen kan sende en ny anmodning.';
String _enDismissConfirmBody(String name) =>
    '$name is not told. They can send a new request.';
String _klDismissConfirmBody(String name) => _enDismissConfirmBody(name);

// ---- adminVerification.statusMitid ----
String _daStatusMitid(String when) => 'Verificeret med MitID $when.';
String _enStatusMitid(String when) => 'Verified with MitID $when.';
String _klStatusMitid(String when) => _enStatusMitid(when);

// ---- adminVerification.statusTheta ----
String _daStatusTheta(String when, String? by) => by != null && by.isNotEmpty
    ? 'Verificeret af Theta $when af $by.'
    : 'Verificeret af Theta $when.';
String _enStatusTheta(String when, String? by) => by != null && by.isNotEmpty
    ? 'Verified by Theta $when by $by.'
    : 'Verified by Theta $when.';
String _klStatusTheta(String when, String? by) => _enStatusTheta(when, by);

// ---- adminVerification.statusThetaNote ----
String _daStatusThetaNote(String note) => 'Note: $note';
String _enStatusThetaNote(String note) => 'Note: $note';
String _klStatusThetaNote(String note) => 'Note: $note';

// ---- adminVerification.revokeConfirmBody ----
String _daRevokeConfirmBody(String name) =>
    '$name er ikke længere verificeret af Theta og kan kun læse med, når verificering er obligatorisk. Medlemskaber bliver stående.';
String _enRevokeConfirmBody(String name) =>
    '$name is no longer verified by Theta and can only read along once verification is mandatory. Memberships stay.';
String _klRevokeConfirmBody(String name) => _enRevokeConfirmBody(name);

// ---- adminVerification.grantHeading ----
String _daGrantHeading(String name) => 'Verificér $name';
String _enGrantHeading(String name) => 'Verify $name';
String _klGrantHeading(String name) => _enGrantHeading(name);

// ---- adminVerification.granted ----
String _daGranted(String name) => '$name er nu verificeret af Theta.';
String _enGranted(String name) => '$name is now verified by Theta.';
String _klGranted(String name) => _enGranted(name);
