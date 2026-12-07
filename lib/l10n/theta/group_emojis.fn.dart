// HAND-WRITTEN Dart ports of the function messages in groupEmojis.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_emojis.dart';

typedef GroupEmojisTitleFn = String Function(String group);
typedef GroupEmojisAddedByFn = String Function(String name);
typedef GroupEmojisReuseEmojiFn = String Function(String shortcode);

// ---- groupEmojis.title ----
// da (upstream, compiled): (group) => `Emojis \u2014 ${group}`
// en (upstream, compiled): (group) => `Emojis \u2014 ${group}`
// kl (upstream, compiled): (group) => `Emojit \u2014 ${group}`
String _daTitle(String group) => 'Emojis — $group';
String _enTitle(String group) => 'Emojis — $group';
String _klTitle(String group) => 'Emojit — $group';

// ---- groupEmojis.addedBy ----
// da (upstream, compiled): (name) => `Tilf\xF8jet af ${name}`
// en (upstream, compiled): (name) => `Added by ${name}`
// kl (upstream, compiled): (name) => `${name}: ilanngussaa`
String _daAddedBy(String name) => 'Tilføjet af $name';
String _enAddedBy(String name) => 'Added by $name';
String _klAddedBy(String name) => '$name: ilanngussaa';

// ---- groupEmojis.reuseEmoji ----
// da (upstream, compiled): (shortcode) => `Brug :${shortcode}:`
// en (upstream, compiled): (shortcode) => `Use :${shortcode}:`
// kl (upstream, compiled): (shortcode) => `Brug :${shortcode}:`
String _daReuseEmoji(String shortcode) => 'Brug :$shortcode:';
String _enReuseEmoji(String shortcode) => 'Use :$shortcode:';
String _klReuseEmoji(String shortcode) => ':$shortcode: atoruk';
