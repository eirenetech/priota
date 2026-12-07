// HAND-WRITTEN Dart ports of the function messages in cRichContent.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_rich_content.dart';

typedef CRichContentShowImageFn = String Function(Object? a0);
typedef CRichContentPlayVideoFn = String Function(Object? a0);

// ---- cRichContent.showImage ----
// da (upstream, compiled): (n) => `Vis billede ${n}`
// en (upstream, compiled): (n) => `Show image ${n}`
// kl (upstream, compiled): (n) => `Asseq ${n} takutiguk`
String _daShowImage(Object? a0) => todoMessage('cRichContent.showImage', [a0]);
String _enShowImage(Object? a0) => todoMessage('cRichContent.showImage', [a0]);
String _klShowImage(Object? a0) => todoMessage('cRichContent.showImage', [a0]);

// ---- cRichContent.playVideo ----
// da (upstream, compiled): (n) => `Afspil video ${n}`
// en (upstream, compiled): (n) => `Play video ${n}`
// kl (upstream, compiled): (n) => `Video ${n} isiginnaaruk`
String _daPlayVideo(Object? a0) => todoMessage('cRichContent.playVideo', [a0]);
String _enPlayVideo(Object? a0) => todoMessage('cRichContent.playVideo', [a0]);
String _klPlayVideo(Object? a0) => todoMessage('cRichContent.playVideo', [a0]);
