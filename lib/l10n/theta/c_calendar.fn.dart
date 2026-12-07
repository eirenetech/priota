// HAND-WRITTEN Dart ports of the function messages in cCalendar.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_calendar.dart';

typedef CCalendarDayNamesFn = String Function();
typedef CCalendarDayNamesShortFn = String Function();
typedef CCalendarMoreFn = String Function(Object? a0);
typedef CCalendarDayAndMonthFn = String Function(Object? a0, Object? a1);

// ---- cCalendar.dayNames ----
// da (upstream, compiled): () => DAYS_DA
// en (upstream, compiled): () => DAYS_EN
// kl (upstream, compiled): () => DAYS_KL
String _daDayNames() => todoMessage('cCalendar.dayNames', []);
String _enDayNames() => todoMessage('cCalendar.dayNames', []);
String _klDayNames() => todoMessage('cCalendar.dayNames', []);

// ---- cCalendar.dayNamesShort ----
// da (upstream, compiled): () => DAYS_SHORT_DA
// en (upstream, compiled): () => DAYS_SHORT_EN
// kl (upstream, compiled): () => DAYS_SHORT_KL
String _daDayNamesShort() => todoMessage('cCalendar.dayNamesShort', []);
String _enDayNamesShort() => todoMessage('cCalendar.dayNamesShort', []);
String _klDayNamesShort() => todoMessage('cCalendar.dayNamesShort', []);

// ---- cCalendar.more ----
// da (upstream, compiled): (n) => `+${n} mere`
// en (upstream, compiled): (n) => `+${n} more`
// kl (upstream, compiled): (n) => `+${n} allat`
String _daMore(Object? a0) => todoMessage('cCalendar.more', [a0]);
String _enMore(Object? a0) => todoMessage('cCalendar.more', [a0]);
String _klMore(Object? a0) => todoMessage('cCalendar.more', [a0]);

// ---- cCalendar.dayAndMonth ----
// da (upstream, compiled): (day, month) => `${day}. ${month}`
// en (upstream, compiled): (day, month) => `${day} ${month}`
// kl (upstream, compiled): (day, month) => `${day}. ${month}`
String _daDayAndMonth(Object? a0, Object? a1) => todoMessage('cCalendar.dayAndMonth', [a0, a1]);
String _enDayAndMonth(Object? a0, Object? a1) => todoMessage('cCalendar.dayAndMonth', [a0, a1]);
String _klDayAndMonth(Object? a0, Object? a1) => todoMessage('cCalendar.dayAndMonth', [a0, a1]);
