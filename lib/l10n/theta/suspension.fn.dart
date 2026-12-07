// HAND-WRITTEN Dart ports of the function messages in suspension.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'suspension.dart';

typedef SuspensionSuspendedUntilFn = String Function(String until);
typedef SuspensionSuspendedUntilShortFn = String Function(String until);

// ---- suspension.suspendedUntil ----
// da (upstream, compiled): (until) => `Du er suspenderet fra at skrive i gruppen indtil ${until}.`
// en (upstream, compiled): (until) => `You're suspended from posting in the group until ${until}.`
// kl (upstream, compiled): (until) => `${until} tikillugu eqimattami allanissamut tunuartitaavutit.`
String _daSuspendedUntil(String until) =>
    'Du er suspenderet fra at skrive i gruppen indtil $until.';
String _enSuspendedUntil(String until) =>
    "You're suspended from posting in the group until $until.";
String _klSuspendedUntil(String until) =>
    '$until tikillugu eqimattami allanissamut tunuartitaavutit.';

// ---- suspension.suspendedUntilShort ----
// da (upstream, compiled): (until) => `Suspenderet til ${until}`
// en (upstream, compiled): (until) => `Suspended until ${until}`
// kl (upstream, compiled): (until) => `${until} tikillugu tunuartitaavoq`
String _daSuspendedUntilShort(String until) => 'Suspenderet til $until';
String _enSuspendedUntilShort(String until) => 'Suspended until $until';
String _klSuspendedUntilShort(String until) =>
    '$until tikillugu tunuartitaavoq';
