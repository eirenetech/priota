// HAND-WRITTEN Dart ports of the function messages in notifications.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'notifications.dart';

typedef NotificationsQuotedFn = String Function(String text);

// ---- notifications.quoted ----
// da (upstream, compiled): (text) => `\u201C${text}\u201D`
// en (upstream, compiled): (text) => `\u201C${text}\u201D`
// kl (upstream, compiled): (text) => `\u201C${text}\u201D`
String _daQuoted(String text) => '“$text”';
String _enQuoted(String text) => '“$text”';
String _klQuoted(String text) => '“$text”';
