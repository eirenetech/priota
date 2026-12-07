// HAND-WRITTEN Dart ports of the function messages in cProfile.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_profile.dart';

typedef CProfileProfileCardForFn = String Function(Object? a0);
typedef CProfileMemberSinceFn = String Function(Object? a0);
typedef CProfileGroupMemberSinceFn = String Function(Object? a0);

// ---- cProfile.profileCardFor ----
// da (upstream, compiled): (name) => `Profilkort for ${name}`
// en (upstream, compiled): (name) => `Profile card for ${name}`
// kl (upstream, compiled): (name) => `Profilip allagartaa: ${name}`
String _daProfileCardFor(Object? a0) => todoMessage('cProfile.profileCardFor', [a0]);
String _enProfileCardFor(Object? a0) => todoMessage('cProfile.profileCardFor', [a0]);
String _klProfileCardFor(Object? a0) => todoMessage('cProfile.profileCardFor', [a0]);

// ---- cProfile.memberSince ----
// da (upstream, compiled): (date) => `Medlem siden ${date}`
// en (upstream, compiled): (date) => `Member since ${date}`
// kl (upstream, compiled): (date) => `Ilaasortaalerpoq ${date}`
String _daMemberSince(Object? a0) => todoMessage('cProfile.memberSince', [a0]);
String _enMemberSince(Object? a0) => todoMessage('cProfile.memberSince', [a0]);
String _klMemberSince(Object? a0) => todoMessage('cProfile.memberSince', [a0]);

// ---- cProfile.groupMemberSince ----
// da (upstream, compiled): (date) => `Medlem af gruppen siden ${date}`
// en (upstream, compiled): (date) => `Member of the group since ${date}`
// kl (upstream, compiled): (date) => `Eqimattani ilaasortaalerpoq ${date}`
String _daGroupMemberSince(Object? a0) => todoMessage('cProfile.groupMemberSince', [a0]);
String _enGroupMemberSince(Object? a0) => todoMessage('cProfile.groupMemberSince', [a0]);
String _klGroupMemberSince(Object? a0) => todoMessage('cProfile.groupMemberSince', [a0]);
