// HAND-WRITTEN Dart ports of the function messages in cChat.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_chat.dart';

typedef CChatUnreadFn = String Function(Object? a0);

// ---- cChat.unread ----
// da (upstream, compiled): (n) => `${n} ul\xE6ste`
// en (upstream, compiled): (n) => `${n} unread`
// kl (upstream, compiled): (n) => `Atuarneqanngitsut ${n}`
String _daUnread(Object? a0) => todoMessage('cChat.unread', [a0]);
String _enUnread(Object? a0) => todoMessage('cChat.unread', [a0]);
String _klUnread(Object? a0) => todoMessage('cChat.unread', [a0]);
