// HAND-WRITTEN Dart ports of the function messages in cYouTube.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_you_tube.dart';

typedef CYouTubeMoreFn = String Function(Object? a0);
typedef CYouTubeRowFn = String Function(Object? a0, Object? a1, Object? a2);

// ---- cYouTube.more ----
// da (upstream, compiled): (n) => `Vis ${n} mere`
// en (upstream, compiled): (n) => `Show ${n} more`
// kl (upstream, compiled): (n) => `Allat ${n} takutikkit`
String _daMore(Object? a0) => todoMessage('cYouTube.more', [a0]);
String _enMore(Object? a0) => todoMessage('cYouTube.more', [a0]);
String _klMore(Object? a0) => todoMessage('cYouTube.more', [a0]);

// ---- cYouTube.row ----
// da (upstream, compiled): (title, i, n) => `Afspil video fra YouTube${title ? `: ${title}` : ""}, video ${i} af ${n}`
// en (upstream, compiled): (title, i, n) => `Play video from YouTube${title ? `: ${title}` : ""}, video ${i} of ${n}`
// kl (upstream, compiled): (title, i, n) => `YouTube-mit video isiginnaaruk${title ? `: ${title}` : ""}, video ${i}/${n}`
String _daRow(Object? a0, Object? a1, Object? a2) => todoMessage('cYouTube.row', [a0, a1, a2]);
String _enRow(Object? a0, Object? a1, Object? a2) => todoMessage('cYouTube.row', [a0, a1, a2]);
String _klRow(Object? a0, Object? a1, Object? a2) => todoMessage('cYouTube.row', [a0, a1, a2]);
