// HAND-WRITTEN Dart ports of the function messages in cWordlist.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_wordlist.dart';

typedef CWordlistRemoveWordFn = String Function(Object? a0);

// ---- cWordlist.removeWord ----
// da (upstream, compiled): (word) => `Fjern ${word}`
// en (upstream, compiled): (word) => `Remove ${word}`
// kl (upstream, compiled): (word) => `${word} peeruk`
String _daRemoveWord(Object? a0) => todoMessage('cWordlist.removeWord', [a0]);
String _enRemoveWord(Object? a0) => todoMessage('cWordlist.removeWord', [a0]);
String _klRemoveWord(Object? a0) => todoMessage('cWordlist.removeWord', [a0]);
