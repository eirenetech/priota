// HAND-WRITTEN Dart ports of the function messages in grouplessEvents.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groupless_events.dart';

typedef GrouplessEventsRemoveNamedFn = String Function(Object? a0);
typedef GrouplessEventsRemoveTitleFn = String Function(Object? a0);
typedef GrouplessEventsUndoNamedFn = String Function(Object? a0);

// ---- grouplessEvents.removeNamed ----
// da (upstream, compiled): (name) => `Fjern ${name} fra begivenheden`
// en (upstream, compiled): (name) => `Remove ${name} from the event`
// kl (upstream, compiled): (name) => `Fjern ${name} fra begivenheden`
String _daRemoveNamed(Object? a0) => todoMessage('grouplessEvents.removeNamed', [a0]);
String _enRemoveNamed(Object? a0) => todoMessage('grouplessEvents.removeNamed', [a0]);
String _klRemoveNamed(Object? a0) => todoMessage('grouplessEvents.removeNamed', [a0]);

// ---- grouplessEvents.removeTitle ----
// da (upstream, compiled): (name) => `Fjern ${name} fra begivenheden?`
// en (upstream, compiled): (name) => `Remove ${name} from the event?`
// kl (upstream, compiled): (name) => `Fjern ${name} fra begivenheden?`
String _daRemoveTitle(Object? a0) => todoMessage('grouplessEvents.removeTitle', [a0]);
String _enRemoveTitle(Object? a0) => todoMessage('grouplessEvents.removeTitle', [a0]);
String _klRemoveTitle(Object? a0) => todoMessage('grouplessEvents.removeTitle', [a0]);

// ---- grouplessEvents.undoNamed ----
// da (upstream, compiled): (name) => `Fortryd at ${name} blev fjernet`
// en (upstream, compiled): (name) => `Undo removing ${name}`
// kl (upstream, compiled): (name) => `Fortryd at ${name} blev fjernet`
String _daUndoNamed(Object? a0) => todoMessage('grouplessEvents.undoNamed', [a0]);
String _enUndoNamed(Object? a0) => todoMessage('grouplessEvents.undoNamed', [a0]);
String _klUndoNamed(Object? a0) => todoMessage('grouplessEvents.undoNamed', [a0]);
