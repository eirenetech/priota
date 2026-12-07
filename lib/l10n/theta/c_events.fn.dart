// HAND-WRITTEN Dart ports of the function messages in cEvents.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_events.dart';

/// [month] is 0-based (January is 0), as JS `Date.getMonth()`.
typedef CEventsMonthShortFn = String Function(int month);
typedef CEventsPostsFn = String Function(num n);

/// [repeat] is `weekly`, `biweekly`, `triweekly` or `monthly`.
typedef CEventsSeriesRepeatsFn = String Function(String repeat, String until);
typedef CEventsMoreDatesFn = String Function(num n);
typedef CEventsRepeatCappedFn = String Function(num max);
typedef CEventsSignupJoinsGroupFn = String Function(String group);
typedef CEventsMapOfFn = String Function(String address);

// ---- cEvents.monthShort ----
String _daMonthShort(int month) => const [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAJ',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OKT',
  'NOV',
  'DEC',
][month];
String _enMonthShort(int month) => const [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAY',
  'JUN',
  'JUL',
  'AUG',
  'SEP',
  'OCT',
  'NOV',
  'DEC',
][month];
String _klMonthShort(int month) => const [
  'JAN',
  'FEB',
  'MAR',
  'APR',
  'MAJ',
  'JUN',
  'JUL',
  'AGG',
  'SEP',
  'OKT',
  'NOV',
  'DEC',
][month];

// ---- cEvents.posts ----
String _daPosts(num n) => '$n opslag';
String _enPosts(num n) => '$n post${n != 1 ? 's' : ''}';
String _klPosts(num n) => n == 1 ? 'allagarsiussaq 1' : 'allagarsiussat $n';

// ---- cEvents.seriesRepeats ----
String _daSeriesRepeats(String repeat, String until) =>
    'Gentages ${switch (repeat) {
      'monthly' => 'hver måned',
      'biweekly' => 'hver 2. uge',
      'triweekly' => 'hver 3. uge',
      _ => 'hver uge',
    }} til $until';
String _enSeriesRepeats(String repeat, String until) =>
    'Repeats ${switch (repeat) {
      'monthly' => 'every month',
      'biweekly' => 'every 2 weeks',
      'triweekly' => 'every 3 weeks',
      _ => 'every week',
    }} until $until';
String _klSeriesRepeats(String repeat, String until) =>
    '${switch (repeat) {
      'monthly' => 'Qaammammut ataasiarluni',
      'biweekly' => 'Sapaatip akunnerini 2-ni ataasiarluni',
      'triweekly' => 'Sapaatip akunnerini 3-ni ataasiarluni',
      _ => 'Sapaatip akunnerani ataasiarluni',
    }} uteqqittarpoq, $until tikillugu';

// ---- cEvents.moreDates ----
String _daMoreDates(num n) => '+$n flere ${n == 1 ? 'dato' : 'datoer'}';
String _enMoreDates(num n) => '+$n more ${n == 1 ? 'date' : 'dates'}';
String _klMoreDates(num n) => '+$n allat';

// ---- cEvents.repeatCapped ----
String _daRepeatCapped(num max) => 'Serien stopper ved $max datoer.';
String _enRepeatCapped(num max) => 'The series stops at $max dates.';
String _klRepeatCapped(num max) =>
    'Nangeqattaartoq ${klNum(max, '-p', '-ip')} ulluini unissaaq.';

// ---- cEvents.signupJoinsGroup ----
String _daSignupJoinsGroup(String group) =>
    'Tilmeldte bliver også medlem af $group';
String _enSignupJoinsGroup(String group) =>
    'People who sign up also join $group';
String _klSignupJoinsGroup(String group) =>
    'Nalunaartut aamma ${klCase(group, '-mut', '-imut')} ilaasortanngussapput';

// ---- cEvents.mapOf ----
String _daMapOf(String address) => 'Kort over $address';
String _enMapOf(String address) => 'Map of $address';
String _klMapOf(String address) =>
    '${klCase(address, '-mi', '-imi')} nunap assinga';
