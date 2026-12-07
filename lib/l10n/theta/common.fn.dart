// HAND-WRITTEN Dart ports of the function messages in common.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'common.dart';

typedef CommonBackToFn = String Function(String place);

// ---- common.backTo ----
String _daBackTo(String place) => 'Tilbage til $place';
String _enBackTo(String place) => 'Back to $place';
String _klBackTo(String place) => 'Uterit: $place';
