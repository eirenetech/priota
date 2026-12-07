// HAND-WRITTEN Dart ports of the function messages in cAccountCode.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_account_code.dart';

typedef CAccountCodeCodeSentFn = String Function(String email);

// ---- cAccountCode.codeSent ----
String _daCodeSent(String email) => 'Vi har sendt en kode til $email.';
String _enCodeSent(String email) => "We've sent a code to $email.";
String _klCodeSent(String email) => 'Kodi $email-mut nassiupparput.';
