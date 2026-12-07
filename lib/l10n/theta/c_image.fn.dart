// HAND-WRITTEN Dart ports of the function messages in cImage.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_image.dart';

/// [key] is a `CoverFillKey` (next-app/lib/coverFill.ts): white, black,
/// indigo, lightIndigo.
typedef CImageFillNameFn = String Function(String key);
typedef CImageShowImageFn = String Function(num n, num total);
typedef CImagePlayVideoFn = String Function(num n, num total);
typedef CImagePositionFn = String Function(num n, num total);
typedef CImageCommentsFn = String Function(num n);

// ---- cImage.fillName ----
String _daFillName(String key) =>
    const {
      'white': 'Hvid',
      'black': 'Sort',
      'indigo': 'Lilla',
      'lightIndigo': 'Lyselilla',
    }[key] ??
    key;
String _enFillName(String key) =>
    const {
      'white': 'White',
      'black': 'Black',
      'indigo': 'Violet',
      'lightIndigo': 'Light violet',
    }[key] ??
    key;
String _klFillName(String key) =>
    const {
      'white': 'Qaqortoq',
      'black': 'Qernertoq',
      'indigo': 'Tungujortoq',
      'lightIndigo': 'Tungujortuaraq',
    }[key] ??
    key;

// ---- cImage.showImage ----
String _daShowImage(num n, num total) => 'Vis billede $n af $total';
String _enShowImage(num n, num total) => 'Show image $n of $total';
String _klShowImage(num n, num total) => 'Asseq $n/$total takutiguk';

// ---- cImage.playVideo ----
String _daPlayVideo(num n, num total) => 'Afspil video $n af $total';
String _enPlayVideo(num n, num total) => 'Play video $n of $total';
String _klPlayVideo(num n, num total) => 'Video $n/$total isiginnaaruk';

// ---- cImage.position ----
String _daPosition(num n, num total) => 'Billede $n af $total';
String _enPosition(num n, num total) => 'Image $n of $total';
String _klPosition(num n, num total) => 'Asseq $n/$total';

// ---- cImage.comments ----
String _daComments(num n) => '$n kommentar${n != 1 ? 'er' : ''}';
String _enComments(num n) => '$n comment${n != 1 ? 's' : ''}';
String _klComments(num n) => n == 1 ? 'oqaaseqaat 1' : 'oqaaseqaatit $n';
