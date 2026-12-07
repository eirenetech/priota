// HAND-WRITTEN Dart ports of the function messages in cFiles.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_files.dart';

typedef CFilesOpenFn = String Function(String name);

// ---- cFiles.open ----
String _daOpen(String name) => 'Åbn $name';
String _enOpen(String name) => 'Open $name';
String _klOpen(String name) => '$name ammaruk';
