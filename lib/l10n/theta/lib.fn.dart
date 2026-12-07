// HAND-WRITTEN Dart ports of the function messages in lib.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'lib.dart';

typedef LibEditLoadFailedFn = String Function(Object? a0);
typedef LibDeleteFailedFn = String Function(Object? a0);
typedef LibHideFailedFn = String Function(Object? a0);
typedef LibUnhideFailedFn = String Function(Object? a0);
typedef LibIcsSeeEventFn = String Function(Object? a0);

// ---- lib.editLoadFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke hentes til redigering. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't load the ${kind} for editing. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} aaqqissorniarlugu aaneqarsinnaanngilaq. Misileeqqigit.`
String _daEditLoadFailed(Object? a0) => todoMessage('lib.editLoadFailed', [a0]);
String _enEditLoadFailed(Object? a0) => todoMessage('lib.editLoadFailed', [a0]);
String _klEditLoadFailed(Object? a0) => todoMessage('lib.editLoadFailed', [a0]);

// ---- lib.deleteFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke slettes. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't delete the ${kind}. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} peerneqarsinnaanngilaq. Misileeqqigit.`
String _daDeleteFailed(Object? a0) => todoMessage('lib.deleteFailed', [a0]);
String _enDeleteFailed(Object? a0) => todoMessage('lib.deleteFailed', [a0]);
String _klDeleteFailed(Object? a0) => todoMessage('lib.deleteFailed', [a0]);

// ---- lib.hideFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke skjules. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't hide the ${kind}. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} isertorneqarsinnaanngilaq. Misileeqqigit.`
String _daHideFailed(Object? a0) => todoMessage('lib.hideFailed', [a0]);
String _enHideFailed(Object? a0) => todoMessage('lib.hideFailed', [a0]);
String _klHideFailed(Object? a0) => todoMessage('lib.hideFailed', [a0]);

// ---- lib.unhideFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke vises igen. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't show the ${kind} again. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} takutiqqinneqarsinnaanngilaq. Misileeqqigit.`
String _daUnhideFailed(Object? a0) => todoMessage('lib.unhideFailed', [a0]);
String _enUnhideFailed(Object? a0) => todoMessage('lib.unhideFailed', [a0]);
String _klUnhideFailed(Object? a0) => todoMessage('lib.unhideFailed', [a0]);

// ---- lib.icsSeeEvent ----
// da (upstream, compiled): (url) => `Se begivenheden: ${url}`
// en (upstream, compiled): (url) => `See the event: ${url}`
// kl (upstream, compiled): (url) => `Pisussaq takuuk: ${url}`
String _daIcsSeeEvent(Object? a0) => todoMessage('lib.icsSeeEvent', [a0]);
String _enIcsSeeEvent(Object? a0) => todoMessage('lib.icsSeeEvent', [a0]);
String _klIcsSeeEvent(Object? a0) => todoMessage('lib.icsSeeEvent', [a0]);
