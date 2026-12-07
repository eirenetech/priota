// HAND-WRITTEN Dart ports of the function messages in cEmailChange.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_email_change.dart';

typedef CEmailChangeCodeSentFn = String Function(Object? a0);
typedef CEmailChangeProofIntroFn = String Function(Object? a0);

// ---- cEmailChange.codeSent ----
// da (upstream, compiled): (email) => `Vi har sendt en kode til ${email}.`
// en (upstream, compiled): (email) => `We've sent a code to ${email}.`
// kl (upstream, compiled): (email) => `Kodi ${email}-mut nassiupparput.`
String _daCodeSent(Object? a0) => todoMessage('cEmailChange.codeSent', [a0]);
String _enCodeSent(Object? a0) => todoMessage('cEmailChange.codeSent', [a0]);
String _klCodeSent(Object? a0) => todoMessage('cEmailChange.codeSent', [a0]);

// ---- cEmailChange.proofIntro ----
// da (upstream, compiled): (email) => `Bekr\xE6ft f\xF8rst, at det er dig, med en kode til din nuv\xE6rende adresse, ${email}.`
// en (upstream, compiled): (email) => `First confirm that it's you with a code to your current address, ${email}.`
// kl (upstream, compiled): (email) => `${klCase(email, "-mi", "-imi")} nassiussiffissanniittoq kodi atorlugu kinaanerit uppernarsaqqaaruk.`
String _daProofIntro(Object? a0) => todoMessage('cEmailChange.proofIntro', [a0]);
String _enProofIntro(Object? a0) => todoMessage('cEmailChange.proofIntro', [a0]);
String _klProofIntro(Object? a0) => todoMessage('cEmailChange.proofIntro', [a0]);
