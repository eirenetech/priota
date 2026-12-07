// HAND-WRITTEN Dart ports of the function messages in welcome.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'welcome.dart';

typedef WelcomeInvitedByFn = String Function(String name);
typedef WelcomeRecommendsFn = String Function(String name);

// ---- welcome.invitedBy ----
// da (upstream, compiled): (name) => `${name} inviterede dig`
// en (upstream, compiled): (name) => `${name} invited you`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} qaaqquaatit`
String _daInvitedBy(String name) => '$name inviterede dig';
String _enInvitedBy(String name) => '$name invited you';
String _klInvitedBy(String name) => '${klCase(name, '-p', '-ip')} qaaqquaatit';

// ---- welcome.recommends ----
// da (upstream, compiled): (name) => `${name} anbefaler disse grupper`
// en (upstream, compiled): (name) => `${name} recommends these groups`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} eqimattat makku inassutigai`
String _daRecommends(String name) => '$name anbefaler disse grupper';
String _enRecommends(String name) => '$name recommends these groups';
String _klRecommends(String name) =>
    '${klCase(name, '-p', '-ip')} eqimattat makku inassutigai';
