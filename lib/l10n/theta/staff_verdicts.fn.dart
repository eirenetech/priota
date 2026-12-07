// HAND-WRITTEN Dart ports of the function messages in staffVerdicts.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'staff_verdicts.dart';

typedef StaffVerdictsHideForFn = String Function(Object? a0);
typedef StaffVerdictsDeleteForFn = String Function(Object? a0);
typedef StaffVerdictsDismissForFn = String Function(Object? a0);
typedef StaffVerdictsUnhideForFn = String Function(Object? a0);
typedef StaffVerdictsAuthorFn = String Function(Object? a0);
typedef StaffVerdictsStateFn = String Function(Object? a0);
typedef StaffVerdictsClosedFn = String Function(Object? a0);
typedef StaffVerdictsNoteShownFn = String Function(Object? a0);

// ---- staffVerdicts.hideFor ----
// da (upstream, compiled): (what) => `Skjul ${what}`
// en (upstream, compiled): (what) => `Hide ${what}`
// kl (upstream, compiled): (what) => `Skjul ${what}`
String _daHideFor(Object? a0) => todoMessage('staffVerdicts.hideFor', [a0]);
String _enHideFor(Object? a0) => todoMessage('staffVerdicts.hideFor', [a0]);
String _klHideFor(Object? a0) => todoMessage('staffVerdicts.hideFor', [a0]);

// ---- staffVerdicts.deleteFor ----
// da (upstream, compiled): (what) => `Slet ${what}`
// en (upstream, compiled): (what) => `Delete ${what}`
// kl (upstream, compiled): (what) => `Slet ${what}`
String _daDeleteFor(Object? a0) => todoMessage('staffVerdicts.deleteFor', [a0]);
String _enDeleteFor(Object? a0) => todoMessage('staffVerdicts.deleteFor', [a0]);
String _klDeleteFor(Object? a0) => todoMessage('staffVerdicts.deleteFor', [a0]);

// ---- staffVerdicts.dismissFor ----
// da (upstream, compiled): (what) => `Afvis anmeldelsen af ${what}`
// en (upstream, compiled): (what) => `Dismiss the report of ${what}`
// kl (upstream, compiled): (what) => `Afvis anmeldelsen af ${what}`
String _daDismissFor(Object? a0) => todoMessage('staffVerdicts.dismissFor', [a0]);
String _enDismissFor(Object? a0) => todoMessage('staffVerdicts.dismissFor', [a0]);
String _klDismissFor(Object? a0) => todoMessage('staffVerdicts.dismissFor', [a0]);

// ---- staffVerdicts.unhideFor ----
// da (upstream, compiled): (what) => `Vis ${what} igen`
// en (upstream, compiled): (what) => `Show ${what} again`
// kl (upstream, compiled): (what) => `Vis ${what} igen`
String _daUnhideFor(Object? a0) => todoMessage('staffVerdicts.unhideFor', [a0]);
String _enUnhideFor(Object? a0) => todoMessage('staffVerdicts.unhideFor', [a0]);
String _klUnhideFor(Object? a0) => todoMessage('staffVerdicts.unhideFor', [a0]);

// ---- staffVerdicts.author ----
// da (upstream, compiled): (name) => `Skrevet af ${name}`
// en (upstream, compiled): (name) => `Written by ${name}`
// kl (upstream, compiled): (name) => `Skrevet af ${name}`
String _daAuthor(Object? a0) => todoMessage('staffVerdicts.author', [a0]);
String _enAuthor(Object? a0) => todoMessage('staffVerdicts.author', [a0]);
String _klAuthor(Object? a0) => todoMessage('staffVerdicts.author', [a0]);

// ---- staffVerdicts.state ----
// da (upstream, compiled): (state) => ({ visible: "Synligt i gruppen", hidden: "Skjult af gruppen", staffHidden: "Skjult af Theta", deleted: "Slettet", gone: "V\xE6k med gruppen" })[state]
// en (upstream, compiled): (state) => ({ visible: "Visible in the group", hidden: "Hidden by the group", staffHidden: "Hidden by Theta", deleted: "Deleted", gone: "Gone with its group" })[state]
// kl (upstream, compiled): (state) => ({ visible: "Synligt i gruppen", hidden: "Skjult af gruppen", staffHidden: "Skjult af Theta", deleted: "Slettet", gone: "V\xE6k med gruppen" })[state]
String _daState(Object? a0) => todoMessage('staffVerdicts.state', [a0]);
String _enState(Object? a0) => todoMessage('staffVerdicts.state', [a0]);
String _klState(Object? a0) => todoMessage('staffVerdicts.state', [a0]);

// ---- staffVerdicts.closed ----
// da (upstream, compiled): (closed) => ({ hidden: "Skjult af Theta", deleted: "Slettet af Theta", dismissed: "Afvist" })[closed]
// en (upstream, compiled): (closed) => ({ hidden: "Hidden by Theta", deleted: "Deleted by Theta", dismissed: "Dismissed" })[closed]
// kl (upstream, compiled): (closed) => ({ hidden: "Skjult af Theta", deleted: "Slettet af Theta", dismissed: "Afvist" })[closed]
String _daClosed(Object? a0) => todoMessage('staffVerdicts.closed', [a0]);
String _enClosed(Object? a0) => todoMessage('staffVerdicts.closed', [a0]);
String _klClosed(Object? a0) => todoMessage('staffVerdicts.closed', [a0]);

// ---- staffVerdicts.noteShown ----
// da (upstream, compiled): (note) => `Note: ${note}`
// en (upstream, compiled): (note) => `Note: ${note}`
// kl (upstream, compiled): (note) => `Note: ${note}`
String _daNoteShown(Object? a0) => todoMessage('staffVerdicts.noteShown', [a0]);
String _enNoteShown(Object? a0) => todoMessage('staffVerdicts.noteShown', [a0]);
String _klNoteShown(Object? a0) => todoMessage('staffVerdicts.noteShown', [a0]);
