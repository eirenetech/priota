// HAND-WRITTEN Dart ports of the function messages in eventAttendance.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_attendance.dart';

typedef EventAttendanceQuestionLabelFn = String Function(Object? a0);
typedef EventAttendanceNoteCountFn = String Function(Object? a0, Object? a1);
typedef EventAttendanceNoteLimitFn = String Function(Object? a0);

// ---- eventAttendance.questionLabel ----
// da (upstream, compiled): (question) => `${question} (valgfri)`
// en (upstream, compiled): (question) => `${question} (optional)`
// kl (upstream, compiled): (question) => `${question} (pisariaqanngitsoq)`
String _daQuestionLabel(Object? a0) => todoMessage('eventAttendance.questionLabel', [a0]);
String _enQuestionLabel(Object? a0) => todoMessage('eventAttendance.questionLabel', [a0]);
String _klQuestionLabel(Object? a0) => todoMessage('eventAttendance.questionLabel', [a0]);

// ---- eventAttendance.noteCount ----
// da (upstream, compiled): (used, max) => `${used}/${max}`
// en (upstream, compiled): (used, max) => `${used}/${max}`
// kl (upstream, compiled): (used, max) => `${used}/${max}`
String _daNoteCount(Object? a0, Object? a1) => todoMessage('eventAttendance.noteCount', [a0, a1]);
String _enNoteCount(Object? a0, Object? a1) => todoMessage('eventAttendance.noteCount', [a0, a1]);
String _klNoteCount(Object? a0, Object? a1) => todoMessage('eventAttendance.noteCount', [a0, a1]);

// ---- eventAttendance.noteLimit ----
// da (upstream, compiled): (max) => `H\xF8jst ${max} tegn.`
// en (upstream, compiled): (max) => `At most ${max} characters.`
// kl (upstream, compiled): (max) => `Annerpaamik naqinnerit ${max}.`
String _daNoteLimit(Object? a0) => todoMessage('eventAttendance.noteLimit', [a0]);
String _enNoteLimit(Object? a0) => todoMessage('eventAttendance.noteLimit', [a0]);
String _klNoteLimit(Object? a0) => todoMessage('eventAttendance.noteLimit', [a0]);
