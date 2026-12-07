// HAND-WRITTEN Dart ports of the function messages in staffVerdicts.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'staff_verdicts.dart';

typedef StaffVerdictsHideForFn = String Function(String what);
typedef StaffVerdictsDeleteForFn = String Function(String what);
typedef StaffVerdictsDismissForFn = String Function(String what);
typedef StaffVerdictsUnhideForFn = String Function(String what);
typedef StaffVerdictsAuthorFn = String Function(String name);

/// [state] is `AdminContentReport.contentState`: visible, hidden,
/// staffHidden, deleted or gone. An unknown value is shown as it is.
typedef StaffVerdictsStateFn = String Function(String state);

/// [closed] is hidden, deleted or dismissed. An unknown value is shown as it is.
typedef StaffVerdictsClosedFn = String Function(String closed);
typedef StaffVerdictsNoteShownFn = String Function(String note);

// ---- staffVerdicts.hideFor ----
// da (upstream, compiled): (what) => `Skjul ${what}`
// en (upstream, compiled): (what) => `Hide ${what}`
// kl (upstream, compiled): (what) => `Skjul ${what}`
String _daHideFor(String what) => 'Skjul $what';
String _enHideFor(String what) => 'Hide $what';
// Not yet translated upstream: the kl side is the English.
String _klHideFor(String what) => _enHideFor(what);

// ---- staffVerdicts.deleteFor ----
// da (upstream, compiled): (what) => `Slet ${what}`
// en (upstream, compiled): (what) => `Delete ${what}`
// kl (upstream, compiled): (what) => `Slet ${what}`
String _daDeleteFor(String what) => 'Slet $what';
String _enDeleteFor(String what) => 'Delete $what';
String _klDeleteFor(String what) => _enDeleteFor(what);

// ---- staffVerdicts.dismissFor ----
// da (upstream, compiled): (what) => `Afvis anmeldelsen af ${what}`
// en (upstream, compiled): (what) => `Dismiss the report of ${what}`
// kl (upstream, compiled): (what) => `Afvis anmeldelsen af ${what}`
String _daDismissFor(String what) => 'Afvis anmeldelsen af $what';
String _enDismissFor(String what) => 'Dismiss the report of $what';
String _klDismissFor(String what) => _enDismissFor(what);

// ---- staffVerdicts.unhideFor ----
// da (upstream, compiled): (what) => `Vis ${what} igen`
// en (upstream, compiled): (what) => `Show ${what} again`
// kl (upstream, compiled): (what) => `Vis ${what} igen`
String _daUnhideFor(String what) => 'Vis $what igen';
String _enUnhideFor(String what) => 'Show $what again';
String _klUnhideFor(String what) => _enUnhideFor(what);

// ---- staffVerdicts.author ----
// da (upstream, compiled): (name) => `Skrevet af ${name}`
// en (upstream, compiled): (name) => `Written by ${name}`
// kl (upstream, compiled): (name) => `Skrevet af ${name}`
String _daAuthor(String name) => 'Skrevet af $name';
String _enAuthor(String name) => 'Written by $name';
String _klAuthor(String name) => _enAuthor(name);

// ---- staffVerdicts.state ----
// da (upstream, compiled): (state) => ({ visible: "Synligt i gruppen", hidden: "Skjult af gruppen", staffHidden: "Skjult af Theta", deleted: "Slettet", gone: "V\xE6k med gruppen" })[state]
// en (upstream, compiled): (state) => ({ visible: "Visible in the group", hidden: "Hidden by the group", staffHidden: "Hidden by Theta", deleted: "Deleted", gone: "Gone with its group" })[state]
// kl (upstream, compiled): (state) => ({ visible: "Synligt i gruppen", hidden: "Skjult af gruppen", staffHidden: "Skjult af Theta", deleted: "Slettet", gone: "V\xE6k med gruppen" })[state]
String _daState(String state) => switch (state) {
  'visible' => 'Synligt i gruppen',
  'hidden' => 'Skjult af gruppen',
  'staffHidden' => 'Skjult af Theta',
  'deleted' => 'Slettet',
  'gone' => 'Væk med gruppen',
  _ => state,
};
String _enState(String state) => switch (state) {
  'visible' => 'Visible in the group',
  'hidden' => 'Hidden by the group',
  'staffHidden' => 'Hidden by Theta',
  'deleted' => 'Deleted',
  'gone' => 'Gone with its group',
  _ => state,
};
String _klState(String state) => _enState(state);

// ---- staffVerdicts.closed ----
// da (upstream, compiled): (closed) => ({ hidden: "Skjult af Theta", deleted: "Slettet af Theta", dismissed: "Afvist" })[closed]
// en (upstream, compiled): (closed) => ({ hidden: "Hidden by Theta", deleted: "Deleted by Theta", dismissed: "Dismissed" })[closed]
// kl (upstream, compiled): (closed) => ({ hidden: "Skjult af Theta", deleted: "Slettet af Theta", dismissed: "Afvist" })[closed]
String _daClosed(String closed) => switch (closed) {
  'hidden' => 'Skjult af Theta',
  'deleted' => 'Slettet af Theta',
  'dismissed' => 'Afvist',
  _ => closed,
};
String _enClosed(String closed) => switch (closed) {
  'hidden' => 'Hidden by Theta',
  'deleted' => 'Deleted by Theta',
  'dismissed' => 'Dismissed',
  _ => closed,
};
String _klClosed(String closed) => _enClosed(closed);

// ---- staffVerdicts.noteShown ----
// da (upstream, compiled): (note) => `Note: ${note}`
// en (upstream, compiled): (note) => `Note: ${note}`
// kl (upstream, compiled): (note) => `Note: ${note}`
String _daNoteShown(String note) => 'Note: $note';
String _enNoteShown(String note) => 'Note: $note';
String _klNoteShown(String note) => _enNoteShown(note);
