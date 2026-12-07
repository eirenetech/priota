// HAND-WRITTEN Dart ports of the function messages in verify.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'verify.dart';

typedef VerifyTakeoverBodyFn = String Function(Object? a0);

// ---- verify.takeoverBody ----
// da (upstream, compiled): (email) => `Dit MitID verificerer allerede en anden konto: ${email}.`
// en (upstream, compiled): (email) => `Your MitID already verifies another account: ${email}.`
// kl (upstream, compiled): (email) => `Dit MitID verificerer allerede en anden konto: ${email}.`
String _daTakeoverBody(Object? a0) => todoMessage('verify.takeoverBody', [a0]);
String _enTakeoverBody(Object? a0) => todoMessage('verify.takeoverBody', [a0]);
String _klTakeoverBody(Object? a0) => todoMessage('verify.takeoverBody', [a0]);
