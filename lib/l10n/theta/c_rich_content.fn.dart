// HAND-WRITTEN Dart ports of the function messages in cRichContent.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_rich_content.dart';

typedef CRichContentShowImageFn = String Function(num n);
typedef CRichContentPlayVideoFn = String Function(num n);

// ---- cRichContent.showImage ----
String _daShowImage(num n) => 'Vis billede $n';
String _enShowImage(num n) => 'Show image $n';
String _klShowImage(num n) => 'Asseq $n takutiguk';

// ---- cRichContent.playVideo ----
String _daPlayVideo(num n) => 'Afspil video $n';
String _enPlayVideo(num n) => 'Play video $n';
String _klPlayVideo(num n) => 'Video $n isiginnaaruk';
