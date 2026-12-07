// HAND-WRITTEN Dart ports of the function messages in cChat.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_chat.dart';

typedef CChatUnreadFn = String Function(num n);

// ---- cChat.unread ----
String _daUnread(num n) => '$n ulæste';
String _enUnread(num n) => '$n unread';
String _klUnread(num n) => 'Atuarneqanngitsut $n';
