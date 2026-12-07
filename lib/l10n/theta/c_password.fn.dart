// HAND-WRITTEN Dart ports of the function messages in cPassword.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_password.dart';

typedef CPasswordCodeIntroFn = String Function(String email);

// ---- cPassword.codeIntro ----
String _daCodeIntro(String email) =>
    'Bekræft, at det er dig, med en kode, som vi sender til $email.';
String _enCodeIntro(String email) =>
    "Confirm that it's you with a code we send to $email.";
String _klCodeIntro(String email) =>
    'Kodi ${klCase(email, '-mut', '-imut')} nassiussarput atorlugu illiunerit uppernarsaruk.';
