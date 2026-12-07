// HAND-WRITTEN Dart ports of the function messages in cAttachments.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_attachments.dart';

typedef CAttachmentsUploadingPercentFn = String Function(Object? a0);
typedef CAttachmentsRemoveMediaFn = String Function(Object? a0, Object? a1);
typedef CAttachmentsRemoveFileFn = String Function(Object? a0);
typedef CAttachmentsMoveLeftFn = String Function(Object? a0);
typedef CAttachmentsMoveRightFn = String Function(Object? a0);
typedef CAttachmentsDescribeMediaFn = String Function(Object? a0, Object? a1);
typedef CAttachmentsDescribeMissingFn = String Function(Object? a0);
typedef CAttachmentsImageNumberFn = String Function(Object? a0);
typedef CAttachmentsVideoNumberFn = String Function(Object? a0);

// ---- cAttachments.uploadingPercent ----
// da (upstream, compiled): (pct) => `Uploader\u2026 ${pct} %`
// en (upstream, compiled): (pct) => `Uploading\u2026 ${pct}%`
// kl (upstream, compiled): (pct) => `Ilineqarpoq\u2026 ${pct} %`
String _daUploadingPercent(Object? a0) => todoMessage('cAttachments.uploadingPercent', [a0]);
String _enUploadingPercent(Object? a0) => todoMessage('cAttachments.uploadingPercent', [a0]);
String _klUploadingPercent(Object? a0) => todoMessage('cAttachments.uploadingPercent', [a0]);

// ---- cAttachments.removeMedia ----
// da (upstream, compiled): (kind, n) => `Fjern ${kind === "video" ? "video" : "billede"} ${n}`
// en (upstream, compiled): (kind, n) => `Remove ${kind === "video" ? "video" : "image"} ${n}`
// kl (upstream, compiled): (kind, n) => `${kind === "video" ? "Video" : "Asseq"} ${n} peeruk`
String _daRemoveMedia(Object? a0, Object? a1) => todoMessage('cAttachments.removeMedia', [a0, a1]);
String _enRemoveMedia(Object? a0, Object? a1) => todoMessage('cAttachments.removeMedia', [a0, a1]);
String _klRemoveMedia(Object? a0, Object? a1) => todoMessage('cAttachments.removeMedia', [a0, a1]);

// ---- cAttachments.removeFile ----
// da (upstream, compiled): (name) => `Fjern ${name}`
// en (upstream, compiled): (name) => `Remove ${name}`
// kl (upstream, compiled): (name) => `${name} peeruk`
String _daRemoveFile(Object? a0) => todoMessage('cAttachments.removeFile', [a0]);
String _enRemoveFile(Object? a0) => todoMessage('cAttachments.removeFile', [a0]);
String _klRemoveFile(Object? a0) => todoMessage('cAttachments.removeFile', [a0]);

// ---- cAttachments.moveLeft ----
// da (upstream, compiled): (n) => `Flyt ${n} til venstre`
// en (upstream, compiled): (n) => `Move ${n} left`
// kl (upstream, compiled): (n) => `${n} saamimmut nuuguk`
String _daMoveLeft(Object? a0) => todoMessage('cAttachments.moveLeft', [a0]);
String _enMoveLeft(Object? a0) => todoMessage('cAttachments.moveLeft', [a0]);
String _klMoveLeft(Object? a0) => todoMessage('cAttachments.moveLeft', [a0]);

// ---- cAttachments.moveRight ----
// da (upstream, compiled): (n) => `Flyt ${n} til h\xF8jre`
// en (upstream, compiled): (n) => `Move ${n} right`
// kl (upstream, compiled): (n) => `${n} talerpimmut nuuguk`
String _daMoveRight(Object? a0) => todoMessage('cAttachments.moveRight', [a0]);
String _enMoveRight(Object? a0) => todoMessage('cAttachments.moveRight', [a0]);
String _klMoveRight(Object? a0) => todoMessage('cAttachments.moveRight', [a0]);

// ---- cAttachments.describeMedia ----
// da (upstream, compiled): (images, videos) => `Beskriv ${images > 1 && videos > 1 ? "dine billeder og videoer" : [images > 1 ? "dine billeder" : images ? "dit billede" : "", videos > 1 ? "dine videoer" : videos ? "din video" : ""].filter(Boolean).join(" og ")}`
// en (upstream, compiled): (images, videos) => `Describe your ${[images > 1 ? "images" : images ? "image" : "", videos > 1 ? "videos" : videos ? "video" : ""].filter(Boolean).join(" and ")}`
// kl (upstream, compiled): (images, videos) => `Beskriv ${images > 1 && videos > 1 ? "dine billeder og videoer" : [images > 1 ? "dine billeder" : images ? "dit billede" : "", videos > 1 ? "dine videoer" : videos ? "din video" : ""].filter(Boolean).join(" og ")}`
String _daDescribeMedia(Object? a0, Object? a1) => todoMessage('cAttachments.describeMedia', [a0, a1]);
String _enDescribeMedia(Object? a0, Object? a1) => todoMessage('cAttachments.describeMedia', [a0, a1]);
String _klDescribeMedia(Object? a0, Object? a1) => todoMessage('cAttachments.describeMedia', [a0, a1]);

// ---- cAttachments.describeMissing ----
// da (upstream, compiled): (n) => `${n} mangler`
// en (upstream, compiled): (n) => `${n} missing`
// kl (upstream, compiled): (n) => `${n} amigaatigineqarput`
String _daDescribeMissing(Object? a0) => todoMessage('cAttachments.describeMissing', [a0]);
String _enDescribeMissing(Object? a0) => todoMessage('cAttachments.describeMissing', [a0]);
String _klDescribeMissing(Object? a0) => todoMessage('cAttachments.describeMissing', [a0]);

// ---- cAttachments.imageNumber ----
// da (upstream, compiled): (n) => `Billede ${n}`
// en (upstream, compiled): (n) => `Picture ${n}`
// kl (upstream, compiled): (n) => `Asseq ${n}`
String _daImageNumber(Object? a0) => todoMessage('cAttachments.imageNumber', [a0]);
String _enImageNumber(Object? a0) => todoMessage('cAttachments.imageNumber', [a0]);
String _klImageNumber(Object? a0) => todoMessage('cAttachments.imageNumber', [a0]);

// ---- cAttachments.videoNumber ----
// da (upstream, compiled): (n) => `Video ${n}`
// en (upstream, compiled): (n) => `Video ${n}`
// kl (upstream, compiled): (n) => `Video ${n}`
String _daVideoNumber(Object? a0) => todoMessage('cAttachments.videoNumber', [a0]);
String _enVideoNumber(Object? a0) => todoMessage('cAttachments.videoNumber', [a0]);
String _klVideoNumber(Object? a0) => todoMessage('cAttachments.videoNumber', [a0]);
