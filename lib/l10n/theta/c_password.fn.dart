// HAND-WRITTEN Dart ports of the function messages in cPassword.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_password.dart';

typedef CPasswordCodeIntroFn = String Function(Object? a0);

// ---- cPassword.codeIntro ----
// da (upstream, compiled): (email) => `Bekr\xE6ft, at det er dig, med en kode, som vi sender til ${email}.`
// en (upstream, compiled): (email) => `Confirm that it's you with a code we send to ${email}.`
// kl (upstream, compiled): (email) => `Kodi ${klCase(email, "-mut", "-imut")} nassiussarput atorlugu illiunerit uppernarsaruk.`
String _daCodeIntro(Object? a0) => todoMessage('cPassword.codeIntro', [a0]);
String _enCodeIntro(Object? a0) => todoMessage('cPassword.codeIntro', [a0]);
String _klCodeIntro(Object? a0) => todoMessage('cPassword.codeIntro', [a0]);
