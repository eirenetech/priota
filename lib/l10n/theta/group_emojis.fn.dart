// HAND-WRITTEN Dart ports of the function messages in groupEmojis.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_emojis.dart';

typedef GroupEmojisTitleFn = String Function(Object? a0);
typedef GroupEmojisAddedByFn = String Function(Object? a0);
typedef GroupEmojisReuseEmojiFn = String Function(Object? a0);

// ---- groupEmojis.title ----
// da (upstream, compiled): (group) => `Emojis \u2014 ${group}`
// en (upstream, compiled): (group) => `Emojis \u2014 ${group}`
// kl (upstream, compiled): (group) => `Emojit \u2014 ${group}`
String _daTitle(Object? a0) => todoMessage('groupEmojis.title', [a0]);
String _enTitle(Object? a0) => todoMessage('groupEmojis.title', [a0]);
String _klTitle(Object? a0) => todoMessage('groupEmojis.title', [a0]);

// ---- groupEmojis.addedBy ----
// da (upstream, compiled): (name) => `Tilf\xF8jet af ${name}`
// en (upstream, compiled): (name) => `Added by ${name}`
// kl (upstream, compiled): (name) => `${name}: ilanngussaa`
String _daAddedBy(Object? a0) => todoMessage('groupEmojis.addedBy', [a0]);
String _enAddedBy(Object? a0) => todoMessage('groupEmojis.addedBy', [a0]);
String _klAddedBy(Object? a0) => todoMessage('groupEmojis.addedBy', [a0]);

// ---- groupEmojis.reuseEmoji ----
// da (upstream, compiled): (shortcode) => `Brug :${shortcode}:`
// en (upstream, compiled): (shortcode) => `Use :${shortcode}:`
// kl (upstream, compiled): (shortcode) => `Brug :${shortcode}:`
String _daReuseEmoji(Object? a0) => todoMessage('groupEmojis.reuseEmoji', [a0]);
String _enReuseEmoji(Object? a0) => todoMessage('groupEmojis.reuseEmoji', [a0]);
String _klReuseEmoji(Object? a0) => todoMessage('groupEmojis.reuseEmoji', [a0]);
