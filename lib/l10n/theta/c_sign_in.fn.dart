// HAND-WRITTEN Dart ports of the function messages in cSignIn.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_sign_in.dart';

typedef CSignInToSeeFn = String Function(String what);

// ---- cSignIn.toSee ----
String _daToSee(String what) => 'for at se $what.';
String _enToSee(String what) => 'to see $what.';
String _klToSee(String what) => '$what takuniarlugu.';
