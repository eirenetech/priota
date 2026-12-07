// HAND-WRITTEN Dart ports of the function messages in lib.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'lib.dart';

typedef LibEditLoadFailedFn = String Function(String kind);
typedef LibDeleteFailedFn = String Function(String kind);
typedef LibHideFailedFn = String Function(String kind);
typedef LibUnhideFailedFn = String Function(String kind);
typedef LibIcsSeeEventFn = String Function(String url);

// ---- lib.editLoadFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke hentes til redigering. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't load the ${kind} for editing. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} aaqqissorniarlugu aaneqarsinnaanngilaq. Misileeqqigit.`
String _daEditLoadFailed(String kind) =>
    '${_subjectDa(kind)} kunne ikke hentes til redigering. Prøv igen.';
String _enEditLoadFailed(String kind) =>
    "Couldn't load the $kind for editing. Please try again.";
String _klEditLoadFailed(String kind) =>
    '${_subjectKl(kind)} aaqqissorniarlugu aaneqarsinnaanngilaq. Misileeqqigit.';

// ---- lib.deleteFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke slettes. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't delete the ${kind}. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} peerneqarsinnaanngilaq. Misileeqqigit.`
String _daDeleteFailed(String kind) =>
    '${_subjectDa(kind)} kunne ikke slettes. Prøv igen.';
String _enDeleteFailed(String kind) =>
    "Couldn't delete the $kind. Please try again.";
String _klDeleteFailed(String kind) =>
    '${_subjectKl(kind)} peerneqarsinnaanngilaq. Misileeqqigit.';

// ---- lib.hideFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke skjules. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't hide the ${kind}. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} isertorneqarsinnaanngilaq. Misileeqqigit.`
String _daHideFailed(String kind) =>
    '${_subjectDa(kind)} kunne ikke skjules. Prøv igen.';
String _enHideFailed(String kind) =>
    "Couldn't hide the $kind. Please try again.";
String _klHideFailed(String kind) =>
    '${_subjectKl(kind)} isertorneqarsinnaanngilaq. Misileeqqigit.';

// ---- lib.unhideFailed ----
// da (upstream, compiled): (kind) => `${SUBJECT_DA[kind]} kunne ikke vises igen. Pr\xF8v igen.`
// en (upstream, compiled): (kind) => `Couldn't show the ${kind} again. Please try again.`
// kl (upstream, compiled): (kind) => `${SUBJECT_KL[kind]} takutiqqinneqarsinnaanngilaq. Misileeqqigit.`
String _daUnhideFailed(String kind) =>
    '${_subjectDa(kind)} kunne ikke vises igen. Prøv igen.';
String _enUnhideFailed(String kind) =>
    "Couldn't show the $kind again. Please try again.";
String _klUnhideFailed(String kind) =>
    '${_subjectKl(kind)} takutiqqinneqarsinnaanngilaq. Misileeqqigit.';

// ---- lib.icsSeeEvent ----
// da (upstream, compiled): (url) => `Se begivenheden: ${url}`
// en (upstream, compiled): (url) => `See the event: ${url}`
// kl (upstream, compiled): (url) => `Pisussaq takuuk: ${url}`
String _daIcsSeeEvent(String url) => 'Se begivenheden: $url';
String _enIcsSeeEvent(String url) => 'See the event: $url';
String _klIcsSeeEvent(String url) => 'Pisussaq takuuk: $url';

/// What `useContentModeration` moderates: `kind` is "post" or "comment".
String _subjectDa(String kind) =>
    const {'post': 'Opslaget', 'comment': 'Kommentaren'}[kind] ?? kind;
String _subjectKl(String kind) =>
    const {'post': 'Allagarsiussaq', 'comment': 'Oqaaseqaat'}[kind] ?? kind;
