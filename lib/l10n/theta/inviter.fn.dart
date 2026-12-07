// HAND-WRITTEN Dart ports of the function messages in inviter.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'inviter.dart';

typedef InviterSignupsFn = String Function(Object? a0);
typedef InviterCreatedOnFn = String Function(Object? a0);

// ---- inviter.signups ----
// da (upstream, compiled): (n) => n === 0 ? "Ingen er kommet med endnu" : n === 1 ? "1 er kommet med" : `${n} er kommet med`
// en (upstream, compiled): (n) => n === 0 ? "Nobody has joined yet" : n === 1 ? "1 has joined" : `${n} have joined`
// kl (upstream, compiled): (n) => n === 0 ? "Suli kinaluunniit isersimanngilaq" : n === 1 ? "Inuk 1 isersimavoq" : `Inuit ${n} isersimapput`
String _daSignups(Object? a0) => todoMessage('inviter.signups', [a0]);
String _enSignups(Object? a0) => todoMessage('inviter.signups', [a0]);
String _klSignups(Object? a0) => todoMessage('inviter.signups', [a0]);

// ---- inviter.createdOn ----
// da (upstream, compiled): (date) => `Lavet ${date}`
// en (upstream, compiled): (date) => `Made ${date}`
// kl (upstream, compiled): (date) => `Pilersinneqarpoq ${date}`
String _daCreatedOn(Object? a0) => todoMessage('inviter.createdOn', [a0]);
String _enCreatedOn(Object? a0) => todoMessage('inviter.createdOn', [a0]);
String _klCreatedOn(Object? a0) => todoMessage('inviter.createdOn', [a0]);
