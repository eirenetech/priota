// HAND-WRITTEN Dart ports of the function messages in adminVerification.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'admin_verification.dart';

typedef AdminVerificationAnnouncedFn = String Function(Object? a0);
typedef AdminVerificationEnforcedFn = String Function(Object? a0);
typedef AdminVerificationUnverifiedFn = String Function(Object? a0);
typedef AdminVerificationAnnounceConfirmBodyFn = String Function(Object? a0, Object? a1);
typedef AdminVerificationAnnounceSentFn = String Function(Object? a0, Object? a1);
typedef AdminVerificationRequestedOnFn = String Function(Object? a0);
typedef AdminVerificationConsentOnFn = String Function(Object? a0);
typedef AdminVerificationDismissConfirmBodyFn = String Function(Object? a0);
typedef AdminVerificationStatusMitidFn = String Function(Object? a0);
typedef AdminVerificationStatusThetaFn = String Function(Object? a0, Object? a1);
typedef AdminVerificationStatusThetaNoteFn = String Function(Object? a0);
typedef AdminVerificationRevokeConfirmBodyFn = String Function(Object? a0);
typedef AdminVerificationGrantHeadingFn = String Function(Object? a0);
typedef AdminVerificationGrantedFn = String Function(Object? a0);

// ---- adminVerification.announced ----
// da (upstream, compiled): (date) => `Verificering bliver obligatorisk den ${date}.`
// en (upstream, compiled): (date) => `Verification becomes mandatory on ${date}.`
// kl (upstream, compiled): (date) => `Verificering bliver obligatorisk den ${date}.`
String _daAnnounced(Object? a0) => todoMessage('adminVerification.announced', [a0]);
String _enAnnounced(Object? a0) => todoMessage('adminVerification.announced', [a0]);
String _klAnnounced(Object? a0) => todoMessage('adminVerification.announced', [a0]);

// ---- adminVerification.enforced ----
// da (upstream, compiled): (date) => `Verificering har v\xE6ret obligatorisk siden den ${date}.`
// en (upstream, compiled): (date) => `Verification has been mandatory since ${date}.`
// kl (upstream, compiled): (date) => `Verificering har v\xE6ret obligatorisk siden den ${date}.`
String _daEnforced(Object? a0) => todoMessage('adminVerification.enforced', [a0]);
String _enEnforced(Object? a0) => todoMessage('adminVerification.enforced', [a0]);
String _klEnforced(Object? a0) => todoMessage('adminVerification.enforced', [a0]);

// ---- adminVerification.unverified ----
// da (upstream, compiled): (n) => n === 1 ? "1 aktiv konto er ikke verificeret." : `${n} aktive konti er ikke verificeret.`
// en (upstream, compiled): (n) => n === 1 ? "1 active account is not verified." : `${n} active accounts are not verified.`
// kl (upstream, compiled): (n) => n === 1 ? "1 aktiv konto er ikke verificeret." : `${n} aktive konti er ikke verificeret.`
String _daUnverified(Object? a0) => todoMessage('adminVerification.unverified', [a0]);
String _enUnverified(Object? a0) => todoMessage('adminVerification.unverified', [a0]);
String _klUnverified(Object? a0) => todoMessage('adminVerification.unverified', [a0]);

// ---- adminVerification.announceConfirmBody ----
// da (upstream, compiled): (n, date) => `${n === 1 ? "1 person" : `${n} personer`} f\xE5r en mail om, at verificering bliver obligatorisk den ${date}. Det kan ikke fortrydes, og varslet kan kun sendes \xE9n gang for datoen.`
// en (upstream, compiled): (n, date) => `${n === 1 ? "1 person" : `${n} people`} will get an email saying verification becomes mandatory on ${date}. This cannot be undone, and the announcement can only be sent once for the date.`
// kl (upstream, compiled): (n, date) => `${n === 1 ? "1 person" : `${n} personer`} f\xE5r en mail om, at verificering bliver obligatorisk den ${date}. Det kan ikke fortrydes, og varslet kan kun sendes \xE9n gang for datoen.`
String _daAnnounceConfirmBody(Object? a0, Object? a1) => todoMessage('adminVerification.announceConfirmBody', [a0, a1]);
String _enAnnounceConfirmBody(Object? a0, Object? a1) => todoMessage('adminVerification.announceConfirmBody', [a0, a1]);
String _klAnnounceConfirmBody(Object? a0, Object? a1) => todoMessage('adminVerification.announceConfirmBody', [a0, a1]);

// ---- adminVerification.announceSent ----
// da (upstream, compiled): (when, n) => `Varslet blev sendt ${when} til ${n === 1 ? "1 person" : `${n} personer`}.`
// en (upstream, compiled): (when, n) => `The announcement was sent ${when} to ${n === 1 ? "1 person" : `${n} people`}.`
// kl (upstream, compiled): (when, n) => `Varslet blev sendt ${when} til ${n === 1 ? "1 person" : `${n} personer`}.`
String _daAnnounceSent(Object? a0, Object? a1) => todoMessage('adminVerification.announceSent', [a0, a1]);
String _enAnnounceSent(Object? a0, Object? a1) => todoMessage('adminVerification.announceSent', [a0, a1]);
String _klAnnounceSent(Object? a0, Object? a1) => todoMessage('adminVerification.announceSent', [a0, a1]);

// ---- adminVerification.requestedOn ----
// da (upstream, compiled): (when) => `Anmodet ${when}`
// en (upstream, compiled): (when) => `Requested ${when}`
// kl (upstream, compiled): (when) => `Anmodet ${when}`
String _daRequestedOn(Object? a0) => todoMessage('adminVerification.requestedOn', [a0]);
String _enRequestedOn(Object? a0) => todoMessage('adminVerification.requestedOn', [a0]);
String _klRequestedOn(Object? a0) => todoMessage('adminVerification.requestedOn', [a0]);

// ---- adminVerification.consentOn ----
// da (upstream, compiled): (when) => `Samtykke til CPR givet ${when}`
// en (upstream, compiled): (when) => `Consent to CPR given ${when}`
// kl (upstream, compiled): (when) => `Samtykke til CPR givet ${when}`
String _daConsentOn(Object? a0) => todoMessage('adminVerification.consentOn', [a0]);
String _enConsentOn(Object? a0) => todoMessage('adminVerification.consentOn', [a0]);
String _klConsentOn(Object? a0) => todoMessage('adminVerification.consentOn', [a0]);

// ---- adminVerification.dismissConfirmBody ----
// da (upstream, compiled): (name) => `${name} f\xE5r ikke besked. Personen kan sende en ny anmodning.`
// en (upstream, compiled): (name) => `${name} is not told. They can send a new request.`
// kl (upstream, compiled): (name) => `${name} f\xE5r ikke besked. Personen kan sende en ny anmodning.`
String _daDismissConfirmBody(Object? a0) => todoMessage('adminVerification.dismissConfirmBody', [a0]);
String _enDismissConfirmBody(Object? a0) => todoMessage('adminVerification.dismissConfirmBody', [a0]);
String _klDismissConfirmBody(Object? a0) => todoMessage('adminVerification.dismissConfirmBody', [a0]);

// ---- adminVerification.statusMitid ----
// da (upstream, compiled): (when) => `Verificeret med MitID ${when}.`
// en (upstream, compiled): (when) => `Verified with MitID ${when}.`
// kl (upstream, compiled): (when) => `Verificeret med MitID ${when}.`
String _daStatusMitid(Object? a0) => todoMessage('adminVerification.statusMitid', [a0]);
String _enStatusMitid(Object? a0) => todoMessage('adminVerification.statusMitid', [a0]);
String _klStatusMitid(Object? a0) => todoMessage('adminVerification.statusMitid', [a0]);

// ---- adminVerification.statusTheta ----
// da (upstream, compiled): (when, by) => by ? `Verificeret af Theta ${when} af ${by}.` : `Verificeret af Theta ${when}.`
// en (upstream, compiled): (when, by) => by ? `Verified by Theta ${when} by ${by}.` : `Verified by Theta ${when}.`
// kl (upstream, compiled): (when, by) => by ? `Verificeret af Theta ${when} af ${by}.` : `Verificeret af Theta ${when}.`
String _daStatusTheta(Object? a0, Object? a1) => todoMessage('adminVerification.statusTheta', [a0, a1]);
String _enStatusTheta(Object? a0, Object? a1) => todoMessage('adminVerification.statusTheta', [a0, a1]);
String _klStatusTheta(Object? a0, Object? a1) => todoMessage('adminVerification.statusTheta', [a0, a1]);

// ---- adminVerification.statusThetaNote ----
// da (upstream, compiled): (note) => `Note: ${note}`
// en (upstream, compiled): (note) => `Note: ${note}`
// kl (upstream, compiled): (note) => `Note: ${note}`
String _daStatusThetaNote(Object? a0) => todoMessage('adminVerification.statusThetaNote', [a0]);
String _enStatusThetaNote(Object? a0) => todoMessage('adminVerification.statusThetaNote', [a0]);
String _klStatusThetaNote(Object? a0) => todoMessage('adminVerification.statusThetaNote', [a0]);

// ---- adminVerification.revokeConfirmBody ----
// da (upstream, compiled): (name) => `${name} er ikke l\xE6ngere verificeret af Theta og kan kun l\xE6se med, n\xE5r verificering er obligatorisk. Medlemskaber bliver st\xE5ende.`
// en (upstream, compiled): (name) => `${name} is no longer verified by Theta and can only read along once verification is mandatory. Memberships stay.`
// kl (upstream, compiled): (name) => `${name} er ikke l\xE6ngere verificeret af Theta og kan kun l\xE6se med, n\xE5r verificering er obligatorisk. Medlemskaber bliver st\xE5ende.`
String _daRevokeConfirmBody(Object? a0) => todoMessage('adminVerification.revokeConfirmBody', [a0]);
String _enRevokeConfirmBody(Object? a0) => todoMessage('adminVerification.revokeConfirmBody', [a0]);
String _klRevokeConfirmBody(Object? a0) => todoMessage('adminVerification.revokeConfirmBody', [a0]);

// ---- adminVerification.grantHeading ----
// da (upstream, compiled): (name) => `Verific\xE9r ${name}`
// en (upstream, compiled): (name) => `Verify ${name}`
// kl (upstream, compiled): (name) => `Verific\xE9r ${name}`
String _daGrantHeading(Object? a0) => todoMessage('adminVerification.grantHeading', [a0]);
String _enGrantHeading(Object? a0) => todoMessage('adminVerification.grantHeading', [a0]);
String _klGrantHeading(Object? a0) => todoMessage('adminVerification.grantHeading', [a0]);

// ---- adminVerification.granted ----
// da (upstream, compiled): (name) => `${name} er nu verificeret af Theta.`
// en (upstream, compiled): (name) => `${name} is now verified by Theta.`
// kl (upstream, compiled): (name) => `${name} er nu verificeret af Theta.`
String _daGranted(Object? a0) => todoMessage('adminVerification.granted', [a0]);
String _enGranted(Object? a0) => todoMessage('adminVerification.granted', [a0]);
String _klGranted(Object? a0) => todoMessage('adminVerification.granted', [a0]);
