// HAND-WRITTEN Dart ports of the function messages in profileLinks.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'profile_links.dart';

typedef ProfileLinksIntroFn = String Function(num n);
typedef ProfileLinksUrlOfFn = String Function(num n);
typedef ProfileLinksLabelOfFn = String Function(num n);
typedef ProfileLinksRemoveFn = String Function(num n);

// ---- profileLinks.intro ----
// da (upstream, compiled): (n) => `Op til ${n} links til steder, hvor man ogs\xE5 kan finde dig.`
// en (upstream, compiled): (n) => `Up to ${n} links to where else people can find you.`
// kl (upstream, compiled): (n) => `Linkit ${n} tikillugit, sumi aamma nassaarineqarsinnaanerit.`
String _daIntro(num n) =>
    'Op til $n links til steder, hvor man også kan finde dig.';
String _enIntro(num n) => 'Up to $n links to where else people can find you.';
String _klIntro(num n) =>
    'Linkit $n tikillugit, sumi aamma nassaarineqarsinnaanerit.';

// ---- profileLinks.urlOf ----
// da (upstream, compiled): (n) => `Adresse p\xE5 link ${n}`
// en (upstream, compiled): (n) => `Address of link ${n}`
// kl (upstream, compiled): (n) => `Linkip ${n} allassimaffia`
String _daUrlOf(num n) => 'Adresse på link $n';
String _enUrlOf(num n) => 'Address of link $n';
String _klUrlOf(num n) => 'Linkip $n allassimaffia';

// ---- profileLinks.labelOf ----
// da (upstream, compiled): (n) => `Titel p\xE5 link ${n}`
// en (upstream, compiled): (n) => `Title of link ${n}`
// kl (upstream, compiled): (n) => `Linkip ${n}: taaguutaa`
String _daLabelOf(num n) => 'Titel på link $n';
String _enLabelOf(num n) => 'Title of link $n';
String _klLabelOf(num n) => 'Linkip $n: taaguutaa';

// ---- profileLinks.remove ----
// da (upstream, compiled): (n) => `Fjern link ${n}`
// en (upstream, compiled): (n) => `Remove link ${n}`
// kl (upstream, compiled): (n) => `Linki ${n} peeruk`
String _daRemove(num n) => 'Fjern link $n';
String _enRemove(num n) => 'Remove link $n';
String _klRemove(num n) => 'Linki $n peeruk';
