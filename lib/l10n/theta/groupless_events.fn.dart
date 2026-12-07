// HAND-WRITTEN Dart ports of the function messages in grouplessEvents.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groupless_events.dart';

typedef GrouplessEventsRemoveNamedFn = String Function(String name);
typedef GrouplessEventsRemoveTitleFn = String Function(String name);
typedef GrouplessEventsUndoNamedFn = String Function(String name);

// ---- grouplessEvents.removeNamed ----
// da (upstream, compiled): (name) => `Fjern ${name} fra begivenheden`
// en (upstream, compiled): (name) => `Remove ${name} from the event`
// kl (upstream, compiled): (name) => `Fjern ${name} fra begivenheden`
String _daRemoveNamed(String name) => 'Fjern $name fra begivenheden';
String _enRemoveNamed(String name) => 'Remove $name from the event';
String _klRemoveNamed(String name) => 'Fjern $name fra begivenheden';

// ---- grouplessEvents.removeTitle ----
// da (upstream, compiled): (name) => `Fjern ${name} fra begivenheden?`
// en (upstream, compiled): (name) => `Remove ${name} from the event?`
// kl (upstream, compiled): (name) => `Fjern ${name} fra begivenheden?`
String _daRemoveTitle(String name) => 'Fjern $name fra begivenheden?';
String _enRemoveTitle(String name) => 'Remove $name from the event?';
String _klRemoveTitle(String name) => 'Fjern $name fra begivenheden?';

// ---- grouplessEvents.undoNamed ----
// da (upstream, compiled): (name) => `Fortryd at ${name} blev fjernet`
// en (upstream, compiled): (name) => `Undo removing ${name}`
// kl (upstream, compiled): (name) => `Fortryd at ${name} blev fjernet`
String _daUndoNamed(String name) => 'Fortryd at $name blev fjernet';
String _enUndoNamed(String name) => 'Undo removing $name';
String _klUndoNamed(String name) => 'Fortryd at $name blev fjernet';
