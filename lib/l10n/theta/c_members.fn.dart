// HAND-WRITTEN Dart ports of the function messages in cMembers.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_members.dart';

typedef CMembersInTotalFn = String Function(Object? a0);

// ---- cMembers.inTotal ----
// da (upstream, compiled): (count) => `${count} i alt`
// en (upstream, compiled): (count) => `${count} in total`
// kl (upstream, compiled): (count) => `${count} katillutik`
String _daInTotal(Object? a0) => todoMessage('cMembers.inTotal', [a0]);
String _enInTotal(Object? a0) => todoMessage('cMembers.inTotal', [a0]);
String _klInTotal(Object? a0) => todoMessage('cMembers.inTotal', [a0]);
