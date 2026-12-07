// HAND-WRITTEN Dart ports of the function messages in cEmailChange.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_email_change.dart';

typedef CEmailChangeCodeSentFn = String Function(String email);
typedef CEmailChangeProofIntroFn = String Function(String email);

// ---- cEmailChange.codeSent ----
String _daCodeSent(String email) => 'Vi har sendt en kode til $email.';
String _enCodeSent(String email) => "We've sent a code to $email.";
String _klCodeSent(String email) => 'Kodi $email-mut nassiupparput.';

// ---- cEmailChange.proofIntro ----
String _daProofIntro(String email) =>
    'Bekræft først, at det er dig, med en kode til din nuværende adresse, $email.';
String _enProofIntro(String email) =>
    "First confirm that it's you with a code to your current address, $email.";
String _klProofIntro(String email) =>
    '${klCase(email, '-mi', '-imi')} nassiussiffissanniittoq kodi atorlugu kinaanerit uppernarsaqqaaruk.';
