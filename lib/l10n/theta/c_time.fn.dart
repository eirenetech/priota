// HAND-WRITTEN Dart ports of the function messages in cTime.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_time.dart';

typedef CTimeMinutesFn = String Function(num n);
typedef CTimeHoursFn = String Function(num n);
typedef CTimeDaysFn = String Function(num n);
typedef CTimeWeeksFn = String Function(num n);

// ---- cTime.minutes ----
String _daMinutes(num n) => '${n}m';
String _enMinutes(num n) => '${n}m';
String _klMinutes(num n) => '${n}m';

// ---- cTime.hours ----
String _daHours(num n) => '${n}t';
String _enHours(num n) => '${n}h';
String _klHours(num n) => '${n}t';

// ---- cTime.days ----
String _daDays(num n) => '${n}d';
String _enDays(num n) => '${n}d';
String _klDays(num n) => '${n}u';

// ---- cTime.weeks ----
String _daWeeks(num n) => '${n}u';
String _enWeeks(num n) => '${n}w';
String _klWeeks(num n) => '${n}s';
