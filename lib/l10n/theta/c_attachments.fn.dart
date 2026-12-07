// HAND-WRITTEN Dart ports of the function messages in cAttachments.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_attachments.dart';

typedef CAttachmentsUploadingPercentFn = String Function(num pct);

/// [kind] is `video` or `image`.
typedef CAttachmentsRemoveMediaFn = String Function(String kind, num n);
typedef CAttachmentsRemoveFileFn = String Function(String name);
typedef CAttachmentsMoveLeftFn = String Function(num n);
typedef CAttachmentsMoveRightFn = String Function(num n);
typedef CAttachmentsDescribeMediaFn = String Function(num images, num videos);
typedef CAttachmentsDescribeMissingFn = String Function(num n);
typedef CAttachmentsImageNumberFn = String Function(num n);
typedef CAttachmentsVideoNumberFn = String Function(num n);

// ---- cAttachments.uploadingPercent ----
String _daUploadingPercent(num pct) => 'Uploader… $pct %';
String _enUploadingPercent(num pct) => 'Uploading… $pct%';
String _klUploadingPercent(num pct) => 'Ilineqarpoq… $pct %';

// ---- cAttachments.removeMedia ----
String _daRemoveMedia(String kind, num n) =>
    'Fjern ${kind == 'video' ? 'video' : 'billede'} $n';
String _enRemoveMedia(String kind, num n) =>
    'Remove ${kind == 'video' ? 'video' : 'image'} $n';
String _klRemoveMedia(String kind, num n) =>
    '${kind == 'video' ? 'Video' : 'Asseq'} $n peeruk';

// ---- cAttachments.removeFile ----
String _daRemoveFile(String name) => 'Fjern $name';
String _enRemoveFile(String name) => 'Remove $name';
String _klRemoveFile(String name) => '$name peeruk';

// ---- cAttachments.moveLeft ----
String _daMoveLeft(num n) => 'Flyt $n til venstre';
String _enMoveLeft(num n) => 'Move $n left';
String _klMoveLeft(num n) => '$n saamimmut nuuguk';

// ---- cAttachments.moveRight ----
String _daMoveRight(num n) => 'Flyt $n til højre';
String _enMoveRight(num n) => 'Move $n right';
String _klMoveRight(num n) => '$n talerpimmut nuuguk';

// ---- cAttachments.describeMedia ----
String _daDescribeMedia(num images, num videos) {
  final what = images > 1 && videos > 1
      ? 'dine billeder og videoer'
      : [
          images > 1 ? 'dine billeder' : (images != 0 ? 'dit billede' : ''),
          videos > 1 ? 'dine videoer' : (videos != 0 ? 'din video' : ''),
        ].where((s) => s.isNotEmpty).join(' og ');
  return 'Beskriv $what';
}

String _enDescribeMedia(num images, num videos) {
  final what = [
    images > 1 ? 'images' : (images != 0 ? 'image' : ''),
    videos > 1 ? 'videos' : (videos != 0 ? 'video' : ''),
  ].where((s) => s.isNotEmpty).join(' and ');
  return 'Describe your $what';
}

String _klDescribeMedia(num images, num videos) => images != 0 && videos != 0
    ? 'Assitit videoliatillu nassuiakkit'
    : videos != 0
    ? (videos > 1 ? 'Videoliatit nassuiakkit' : 'Videoliat nassuiaruk')
    : (images > 1 ? 'Assitit nassuiakkit' : 'Asseq nassuiaruk');

// ---- cAttachments.describeMissing ----
String _daDescribeMissing(num n) => '$n mangler';
String _enDescribeMissing(num n) => '$n missing';
String _klDescribeMissing(num n) => '$n amigaatigineqarput';

// ---- cAttachments.imageNumber ----
String _daImageNumber(num n) => 'Billede $n';
String _enImageNumber(num n) => 'Picture $n';
String _klImageNumber(num n) => 'Asseq $n';

// ---- cAttachments.videoNumber ----
String _daVideoNumber(num n) => 'Video $n';
String _enVideoNumber(num n) => 'Video $n';
String _klVideoNumber(num n) => 'Video $n';
