// HAND-WRITTEN Dart ports of the function messages in profileLinks.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'profile_links.dart';

typedef ProfileLinksIntroFn = String Function(Object? a0);
typedef ProfileLinksUrlOfFn = String Function(Object? a0);
typedef ProfileLinksLabelOfFn = String Function(Object? a0);
typedef ProfileLinksRemoveFn = String Function(Object? a0);

// ---- profileLinks.intro ----
// da (upstream, compiled): (n) => `Op til ${n} links til steder, hvor man ogs\xE5 kan finde dig.`
// en (upstream, compiled): (n) => `Up to ${n} links to where else people can find you.`
// kl (upstream, compiled): (n) => `Linkit ${n} tikillugit, sumi aamma nassaarineqarsinnaanerit.`
String _daIntro(Object? a0) => todoMessage('profileLinks.intro', [a0]);
String _enIntro(Object? a0) => todoMessage('profileLinks.intro', [a0]);
String _klIntro(Object? a0) => todoMessage('profileLinks.intro', [a0]);

// ---- profileLinks.urlOf ----
// da (upstream, compiled): (n) => `Adresse p\xE5 link ${n}`
// en (upstream, compiled): (n) => `Address of link ${n}`
// kl (upstream, compiled): (n) => `Linkip ${n} allassimaffia`
String _daUrlOf(Object? a0) => todoMessage('profileLinks.urlOf', [a0]);
String _enUrlOf(Object? a0) => todoMessage('profileLinks.urlOf', [a0]);
String _klUrlOf(Object? a0) => todoMessage('profileLinks.urlOf', [a0]);

// ---- profileLinks.labelOf ----
// da (upstream, compiled): (n) => `Titel p\xE5 link ${n}`
// en (upstream, compiled): (n) => `Title of link ${n}`
// kl (upstream, compiled): (n) => `Linkip ${n}: taaguutaa`
String _daLabelOf(Object? a0) => todoMessage('profileLinks.labelOf', [a0]);
String _enLabelOf(Object? a0) => todoMessage('profileLinks.labelOf', [a0]);
String _klLabelOf(Object? a0) => todoMessage('profileLinks.labelOf', [a0]);

// ---- profileLinks.remove ----
// da (upstream, compiled): (n) => `Fjern link ${n}`
// en (upstream, compiled): (n) => `Remove link ${n}`
// kl (upstream, compiled): (n) => `Linki ${n} peeruk`
String _daRemove(Object? a0) => todoMessage('profileLinks.remove', [a0]);
String _enRemove(Object? a0) => todoMessage('profileLinks.remove', [a0]);
String _klRemove(Object? a0) => todoMessage('profileLinks.remove', [a0]);
