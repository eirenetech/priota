// HAND-WRITTEN Dart ports of the function messages in eventOrganizers.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_organizers.dart';

typedef EventOrganizersAddEditorFn = String Function(Object? a0);
typedef EventOrganizersRemoveEditorFn = String Function(Object? a0);

// ---- eventOrganizers.addEditor ----
// da (upstream, compiled): (name) => `G\xF8r ${name} til redakt\xF8r`
// en (upstream, compiled): (name) => `Make ${name} an editor`
// kl (upstream, compiled): (name) => `G\xF8r ${name} til redakt\xF8r`
String _daAddEditor(Object? a0) => todoMessage('eventOrganizers.addEditor', [a0]);
String _enAddEditor(Object? a0) => todoMessage('eventOrganizers.addEditor', [a0]);
String _klAddEditor(Object? a0) => todoMessage('eventOrganizers.addEditor', [a0]);

// ---- eventOrganizers.removeEditor ----
// da (upstream, compiled): (name) => `Fjern ${name} som redakt\xF8r`
// en (upstream, compiled): (name) => `Remove ${name} as editor`
// kl (upstream, compiled): (name) => `Fjern ${name} som redakt\xF8r`
String _daRemoveEditor(Object? a0) => todoMessage('eventOrganizers.removeEditor', [a0]);
String _enRemoveEditor(Object? a0) => todoMessage('eventOrganizers.removeEditor', [a0]);
String _klRemoveEditor(Object? a0) => todoMessage('eventOrganizers.removeEditor', [a0]);
