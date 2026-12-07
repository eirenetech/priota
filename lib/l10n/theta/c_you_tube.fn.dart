// HAND-WRITTEN Dart ports of the function messages in cYouTube.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_you_tube.dart';

typedef CYouTubeMoreFn = String Function(num n);
typedef CYouTubeRowFn = String Function(String? title, num i, num n);

String _titled(String? title) =>
    title != null && title.isNotEmpty ? ': $title' : '';

// ---- cYouTube.more ----
String _daMore(num n) => 'Vis $n mere';
String _enMore(num n) => 'Show $n more';
String _klMore(num n) => 'Allat $n takutikkit';

// ---- cYouTube.row ----
String _daRow(String? title, num i, num n) =>
    'Afspil video fra YouTube${_titled(title)}, video $i af $n';
String _enRow(String? title, num i, num n) =>
    'Play video from YouTube${_titled(title)}, video $i of $n';
String _klRow(String? title, num i, num n) =>
    'YouTube-mit video isiginnaaruk${_titled(title)}, video $i/$n';
