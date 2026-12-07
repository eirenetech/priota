// HAND-WRITTEN Dart ports of the function messages in cImage.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_image.dart';

typedef CImageFillNameFn = String Function(Object? a0);
typedef CImageShowImageFn = String Function(Object? a0, Object? a1);
typedef CImagePlayVideoFn = String Function(Object? a0, Object? a1);
typedef CImagePositionFn = String Function(Object? a0, Object? a1);
typedef CImageCommentsFn = String Function(Object? a0);

// ---- cImage.fillName ----
// da (upstream, compiled): (key) => FILL_DA[key]
// en (upstream, compiled): (key) => FILL_EN[key]
// kl (upstream, compiled): (key) => FILL_DA[key]
String _daFillName(Object? a0) => todoMessage('cImage.fillName', [a0]);
String _enFillName(Object? a0) => todoMessage('cImage.fillName', [a0]);
String _klFillName(Object? a0) => todoMessage('cImage.fillName', [a0]);

// ---- cImage.showImage ----
// da (upstream, compiled): (n, total) => `Vis billede ${n} af ${total}`
// en (upstream, compiled): (n, total) => `Show image ${n} of ${total}`
// kl (upstream, compiled): (n, total) => `Asseq ${n}/${total} takutiguk`
String _daShowImage(Object? a0, Object? a1) => todoMessage('cImage.showImage', [a0, a1]);
String _enShowImage(Object? a0, Object? a1) => todoMessage('cImage.showImage', [a0, a1]);
String _klShowImage(Object? a0, Object? a1) => todoMessage('cImage.showImage', [a0, a1]);

// ---- cImage.playVideo ----
// da (upstream, compiled): (n, total) => `Afspil video ${n} af ${total}`
// en (upstream, compiled): (n, total) => `Play video ${n} of ${total}`
// kl (upstream, compiled): (n, total) => `Video ${n}/${total} isiginnaaruk`
String _daPlayVideo(Object? a0, Object? a1) => todoMessage('cImage.playVideo', [a0, a1]);
String _enPlayVideo(Object? a0, Object? a1) => todoMessage('cImage.playVideo', [a0, a1]);
String _klPlayVideo(Object? a0, Object? a1) => todoMessage('cImage.playVideo', [a0, a1]);

// ---- cImage.position ----
// da (upstream, compiled): (n, total) => `Billede ${n} af ${total}`
// en (upstream, compiled): (n, total) => `Image ${n} of ${total}`
// kl (upstream, compiled): (n, total) => `Asseq ${n}/${total}`
String _daPosition(Object? a0, Object? a1) => todoMessage('cImage.position', [a0, a1]);
String _enPosition(Object? a0, Object? a1) => todoMessage('cImage.position', [a0, a1]);
String _klPosition(Object? a0, Object? a1) => todoMessage('cImage.position', [a0, a1]);

// ---- cImage.comments ----
// da (upstream, compiled): (n) => `${n} kommentar${n !== 1 ? "er" : ""}`
// en (upstream, compiled): (n) => `${n} comment${n !== 1 ? "s" : ""}`
// kl (upstream, compiled): (n) => n === 1 ? "oqaaseqaat 1" : `oqaaseqaatit ${n}`
String _daComments(Object? a0) => todoMessage('cImage.comments', [a0]);
String _enComments(Object? a0) => todoMessage('cImage.comments', [a0]);
String _klComments(Object? a0) => todoMessage('cImage.comments', [a0]);
