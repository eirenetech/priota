// HAND-WRITTEN Dart ports of the function messages in cTime.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_time.dart';

typedef CTimeMinutesFn = String Function(Object? a0);
typedef CTimeHoursFn = String Function(Object? a0);
typedef CTimeDaysFn = String Function(Object? a0);
typedef CTimeWeeksFn = String Function(Object? a0);

// ---- cTime.minutes ----
// da (upstream, compiled): (n) => `${n}m`
// en (upstream, compiled): (n) => `${n}m`
// kl (upstream, compiled): (n) => `${n}m`
String _daMinutes(Object? a0) => todoMessage('cTime.minutes', [a0]);
String _enMinutes(Object? a0) => todoMessage('cTime.minutes', [a0]);
String _klMinutes(Object? a0) => todoMessage('cTime.minutes', [a0]);

// ---- cTime.hours ----
// da (upstream, compiled): (n) => `${n}t`
// en (upstream, compiled): (n) => `${n}h`
// kl (upstream, compiled): (n) => `${n}t`
String _daHours(Object? a0) => todoMessage('cTime.hours', [a0]);
String _enHours(Object? a0) => todoMessage('cTime.hours', [a0]);
String _klHours(Object? a0) => todoMessage('cTime.hours', [a0]);

// ---- cTime.days ----
// da (upstream, compiled): (n) => `${n}d`
// en (upstream, compiled): (n) => `${n}d`
// kl (upstream, compiled): (n) => `${n}u`
String _daDays(Object? a0) => todoMessage('cTime.days', [a0]);
String _enDays(Object? a0) => todoMessage('cTime.days', [a0]);
String _klDays(Object? a0) => todoMessage('cTime.days', [a0]);

// ---- cTime.weeks ----
// da (upstream, compiled): (n) => `${n}u`
// en (upstream, compiled): (n) => `${n}w`
// kl (upstream, compiled): (n) => `${n}s`
String _daWeeks(Object? a0) => todoMessage('cTime.weeks', [a0]);
String _enWeeks(Object? a0) => todoMessage('cTime.weeks', [a0]);
String _klWeeks(Object? a0) => todoMessage('cTime.weeks', [a0]);
