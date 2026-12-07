// HAND-WRITTEN Dart ports of the function messages in cAudio.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_audio.dart';

typedef CAudioPositionOfFn = String Function(Object? a0, Object? a1);
typedef CAudioSpeedFn = String Function(Object? a0);

// ---- cAudio.positionOf ----
// da (upstream, compiled): (at, of) => `${at} af ${of}`
// en (upstream, compiled): (at, of) => `${at} of ${of}`
// kl (upstream, compiled): (at, of) => `${at} / ${of}`
String _daPositionOf(Object? a0, Object? a1) => todoMessage('cAudio.positionOf', [a0, a1]);
String _enPositionOf(Object? a0, Object? a1) => todoMessage('cAudio.positionOf', [a0, a1]);
String _klPositionOf(Object? a0, Object? a1) => todoMessage('cAudio.positionOf', [a0, a1]);

// ---- cAudio.speed ----
// da (upstream, compiled): (x) => `Hastighed ${x}`
// en (upstream, compiled): (x) => `Speed ${x}`
// kl (upstream, compiled): (x) => `Sukkassuseq ${x}`
String _daSpeed(Object? a0) => todoMessage('cAudio.speed', [a0]);
String _enSpeed(Object? a0) => todoMessage('cAudio.speed', [a0]);
String _klSpeed(Object? a0) => todoMessage('cAudio.speed', [a0]);
