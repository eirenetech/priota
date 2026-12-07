// HAND-WRITTEN Dart ports of the function messages in cAccountCode.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_account_code.dart';

typedef CAccountCodeCodeSentFn = String Function(Object? a0);

// ---- cAccountCode.codeSent ----
// da (upstream, compiled): (email) => `Vi har sendt en kode til ${email}.`
// en (upstream, compiled): (email) => `We've sent a code to ${email}.`
// kl (upstream, compiled): (email) => `Kodi ${email}-mut nassiupparput.`
String _daCodeSent(Object? a0) => todoMessage('cAccountCode.codeSent', [a0]);
String _enCodeSent(Object? a0) => todoMessage('cAccountCode.codeSent', [a0]);
String _klCodeSent(Object? a0) => todoMessage('cAccountCode.codeSent', [a0]);
