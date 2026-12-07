// HAND-WRITTEN Dart ports of the function messages in cAudio.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_audio.dart';

typedef CAudioPositionOfFn = String Function(String at, String of);
typedef CAudioSpeedFn = String Function(String x);

// ---- cAudio.positionOf ----
String _daPositionOf(String at, String of) => '$at af $of';
String _enPositionOf(String at, String of) => '$at of $of';
String _klPositionOf(String at, String of) => '$at / $of';

// ---- cAudio.speed ----
String _daSpeed(String x) => 'Hastighed $x';
String _enSpeed(String x) => 'Speed $x';
String _klSpeed(String x) => 'Sukkassuseq $x';
