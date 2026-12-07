// HAND-WRITTEN Dart ports of the function messages in cCalendar.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_calendar.dart';

/// The weekday names, Monday first.
typedef CCalendarDayNamesFn = List<String> Function();
typedef CCalendarDayNamesShortFn = List<String> Function();
typedef CCalendarMoreFn = String Function(num n);
typedef CCalendarDayAndMonthFn = String Function(num day, String month);

// ---- cCalendar.dayNames ----
List<String> _daDayNames() => const [
  'Man',
  'Tir',
  'Ons',
  'Tor',
  'Fre',
  'Lør',
  'Søn',
];
List<String> _enDayNames() => const [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
List<String> _klDayNames() => const [
  'Ata',
  'Mar',
  'Pin',
  'Sis',
  'Tal',
  'Arf',
  'Sap',
];

// ---- cCalendar.dayNamesShort ----
List<String> _daDayNamesShort() => const [
  'Ma',
  'Ti',
  'On',
  'To',
  'Fr',
  'Lø',
  'Sø',
];
List<String> _enDayNamesShort() => const [
  'Mo',
  'Tu',
  'We',
  'Th',
  'Fr',
  'Sa',
  'Su',
];
List<String> _klDayNamesShort() => const [
  'At',
  'Ma',
  'Pi',
  'Si',
  'Ta',
  'Ar',
  'Sa',
];

// ---- cCalendar.more ----
String _daMore(num n) => '+$n mere';
String _enMore(num n) => '+$n more';
String _klMore(num n) => '+$n allat';

// ---- cCalendar.dayAndMonth ----
String _daDayAndMonth(num day, String month) => '$day. $month';
String _enDayAndMonth(num day, String month) => '$day $month';
String _klDayAndMonth(num day, String month) => '$day. $month';
