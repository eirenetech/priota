// HAND-WRITTEN Dart ports of the function messages in cEmoji.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_emoji.dart';

typedef CEmojiCategoryFn = String Function(Object? a0);

// ---- cEmoji.category ----
// da (upstream, compiled): (key) => CATEGORIES_DA[key]
// en (upstream, compiled): (key) => CATEGORIES_EN[key]
// kl (upstream, compiled): (key) => CATEGORIES_KL[key]
String _daCategory(Object? a0) => todoMessage('cEmoji.category', [a0]);
String _enCategory(Object? a0) => todoMessage('cEmoji.category', [a0]);
String _klCategory(Object? a0) => todoMessage('cEmoji.category', [a0]);
