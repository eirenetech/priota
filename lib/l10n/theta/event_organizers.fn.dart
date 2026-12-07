// HAND-WRITTEN Dart ports of the function messages in eventOrganizers.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_organizers.dart';

typedef EventOrganizersAddEditorFn = String Function(String name);
typedef EventOrganizersRemoveEditorFn = String Function(String name);

// ---- eventOrganizers.addEditor ----
// da (upstream, compiled): (name) => `G\xF8r ${name} til redakt\xF8r`
// en (upstream, compiled): (name) => `Make ${name} an editor`
// kl (upstream, compiled): (name) => `G\xF8r ${name} til redakt\xF8r`
String _daAddEditor(String name) => "Gør $name til redaktør";
String _enAddEditor(String name) => "Make $name an editor";
String _klAddEditor(String name) => "$name aaqqissuisunngortiguk";

// ---- eventOrganizers.removeEditor ----
// da (upstream, compiled): (name) => `Fjern ${name} som redakt\xF8r`
// en (upstream, compiled): (name) => `Remove ${name} as editor`
// kl (upstream, compiled): (name) => `Fjern ${name} som redakt\xF8r`
String _daRemoveEditor(String name) => "Fjern $name som redaktør";
String _enRemoveEditor(String name) => "Remove $name as editor";
String _klRemoveEditor(String name) => "$name aaqqissuisutut peeruk";
