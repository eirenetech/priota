// HAND-WRITTEN Dart ports of the function messages in eventAttendance.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_attendance.dart';

typedef EventAttendanceQuestionLabelFn = String Function(String question);
typedef EventAttendanceNoteCountFn = String Function(num used, num max);
typedef EventAttendanceNoteLimitFn = String Function(num max);

// ---- eventAttendance.questionLabel ----
// da (upstream, compiled): (question) => `${question} (valgfri)`
// en (upstream, compiled): (question) => `${question} (optional)`
// kl (upstream, compiled): (question) => `${question} (pisariaqanngitsoq)`
String _daQuestionLabel(String question) => "$question (valgfri)";
String _enQuestionLabel(String question) => "$question (optional)";
String _klQuestionLabel(String question) => "$question (pisariaqanngitsoq)";

// ---- eventAttendance.noteCount ----
// da (upstream, compiled): (used, max) => `${used}/${max}`
// en (upstream, compiled): (used, max) => `${used}/${max}`
// kl (upstream, compiled): (used, max) => `${used}/${max}`
String _daNoteCount(num used, num max) => "$used/$max";
String _enNoteCount(num used, num max) => "$used/$max";
String _klNoteCount(num used, num max) => "$used/$max";

// ---- eventAttendance.noteLimit ----
// da (upstream, compiled): (max) => `H\xF8jst ${max} tegn.`
// en (upstream, compiled): (max) => `At most ${max} characters.`
// kl (upstream, compiled): (max) => `Annerpaamik naqinnerit ${max}.`
String _daNoteLimit(num max) => "Højst $max tegn.";
String _enNoteLimit(num max) => "At most $max characters.";
String _klNoteLimit(num max) => "Annerpaamik naqinnerit $max.";
