// HAND-WRITTEN Dart ports of the function messages in cWordlist.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_wordlist.dart';

typedef CWordlistRemoveWordFn = String Function(String word);

// ---- cWordlist.removeWord ----
String _daRemoveWord(String word) => 'Fjern $word';
String _enRemoveWord(String word) => 'Remove $word';
String _klRemoveWord(String word) => '$word peeruk';
