// HAND-WRITTEN Dart ports of the function messages in common.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'common.dart';

typedef CommonBackToFn = String Function(Object? a0);

// ---- common.backTo ----
// da (upstream, compiled): (place) => `Tilbage til ${place}`
// en (upstream, compiled): (place) => `Back to ${place}`
// kl (upstream, compiled): (place) => `Uterit: ${place}`
String _daBackTo(Object? a0) => todoMessage('common.backTo', [a0]);
String _enBackTo(Object? a0) => todoMessage('common.backTo', [a0]);
String _klBackTo(Object? a0) => todoMessage('common.backTo', [a0]);
