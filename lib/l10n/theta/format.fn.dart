// HAND-WRITTEN Dart ports of the function messages in format.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'format.dart';

const _monthsDa = [
  'januar', 'februar', 'marts', 'april', 'maj', 'juni', //
  'juli', 'august', 'september', 'oktober', 'november', 'december',
];
const _monthsEn = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];
const _daysDa = [
  'søndag',
  'mandag',
  'tirsdag',
  'onsdag',
  'torsdag',
  'fredag',
  'lørdag',
];
const _daysEn = [
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
];

/// Greenlandic months only where a sentence inflects them (`kl.monthYear`);
/// a standalone kl date uses the Danish names (the translator's decision).
const _monthsKl = [
  'januaari', 'februaari', 'marsi', 'apriili', 'maaji', 'juuni', //
  'juuli', 'aggusti', 'septembari', 'oktobari', 'novembari', 'decembari',
];
const _daysKl = [
  'sapaat', 'ataasinngorneq', 'marlunngorneq', 'pingasunngorneq', //
  'sisamanngorneq', 'tallimanngorneq', 'arfininngorneq',
];

/// 1-based month.
typedef FormatMonthFn = String Function(num month);

/// 0 = Sunday, as JS `Date#getDay` (Dart's `DateTime.weekday % 7`).
typedef FormatWeekdayFn = String Function(num day);
typedef FormatFullDateFn = String Function(
  String weekday,
  num day,
  String month,
  num year,
);
typedef FormatDateAtTimeFn = String Function(String date, String time);

/// 1-based month.
typedef FormatMonthYearFn = String Function(num month, num year);

/// [n] is the count already formatted ("1.234").
typedef FormatCountFn = String Function(String n, String word);
typedef FormatMemberFn = String Function(num n);
typedef FormatAttendeeFn = String Function(num n);
typedef FormatInterestedFn = String Function(num n);
typedef FormatSubGroupFn = String Function(num n);
typedef FormatCommentFn = String Function(num n);
typedef FormatReactionFn = String Function(num n);
typedef FormatTooLargeFn = String Function(
  String noun,
  String size,
  num limitMb,
);
typedef FormatMunicipalityFn = String Function(String name);

// ---- format.month ----
// da (upstream, compiled): (month) => MONTHS_DA[month - 1]
// en (upstream, compiled): (month) => MONTHS_EN[month - 1]
// kl (upstream, compiled): (month) => MONTHS_DA[month - 1]
String _daMonth(num month) => _monthsDa[month.toInt() - 1];
String _enMonth(num month) => _monthsEn[month.toInt() - 1];
String _klMonth(num month) => _monthsDa[month.toInt() - 1];

// ---- format.weekday ----
// da (upstream, compiled): (day) => DAYS_DA[day]
// en (upstream, compiled): (day) => DAYS_EN[day]
// kl (upstream, compiled): (day) => DAYS_KL[day]
String _daWeekday(num day) => _daysDa[day.toInt()];
String _enWeekday(num day) => _daysEn[day.toInt()];
String _klWeekday(num day) => _daysKl[day.toInt()];

// ---- format.fullDate ----
// da (upstream, compiled): (weekday, day, month, year) => `${weekday} d. ${day}. ${month} ${year}`
// en (upstream, compiled): (weekday, day, month, year) => `${weekday} ${day} ${month} ${year}`
// kl (upstream, compiled): (weekday, day, month, year) => `${weekday} ${day}. ${month} ${year}`
String _daFullDate(String weekday, num day, String month, num year) =>
    '$weekday d. $day. $month $year';
String _enFullDate(String weekday, num day, String month, num year) =>
    '$weekday $day $month $year';
String _klFullDate(String weekday, num day, String month, num year) =>
    '$weekday $day. $month $year';

// ---- format.dateAtTime ----
// da (upstream, compiled): (date, time) => `${date} kl. ${time}`
// en (upstream, compiled): (date, time) => `${date} at ${time}`
// kl (upstream, compiled): (date, time) => `${date} nal. ${time}`
String _daDateAtTime(String date, String time) => '$date kl. $time';
String _enDateAtTime(String date, String time) => '$date at $time';
String _klDateAtTime(String date, String time) => '$date nal. $time';

// ---- format.monthYear ----
// da (upstream, compiled): (month, year) => `${MONTHS_DA[month - 1]} ${year}`
// en (upstream, compiled): (month, year) => `${MONTHS_EN[month - 1]} ${year}`
// kl (upstream, compiled): (month, year) => `${MONTHS_KL[month - 1]}mi ${year}-mi`
String _daMonthYear(num month, num year) =>
    '${_monthsDa[month.toInt() - 1]} $year';
String _enMonthYear(num month, num year) =>
    '${_monthsEn[month.toInt() - 1]} $year';
String _klMonthYear(num month, num year) =>
    '${_monthsKl[month.toInt() - 1]}mi $year-mi';

// ---- format.count ----
// da (upstream, compiled): (n, word) => `${n} ${word}`
// en (upstream, compiled): (n, word) => `${n} ${word}`
// kl (upstream, compiled): (n, word) => `${word} ${n}`
String _daCount(String n, String word) => '$n $word';
String _enCount(String n, String word) => '$n $word';
String _klCount(String n, String word) => '$word $n';

// ---- format.member ----
// da (upstream, compiled): (n) => n === 1 ? "medlem" : "medlemmer"
// en (upstream, compiled): (n) => n === 1 ? "member" : "members"
// kl (upstream, compiled): (n) => n === 1 ? "ilaasortaq" : "ilaasortat"
String _daMember(num n) => n == 1 ? 'medlem' : 'medlemmer';
String _enMember(num n) => n == 1 ? 'member' : 'members';
String _klMember(num n) => n == 1 ? 'ilaasortaq' : 'ilaasortat';

// ---- format.attendee ----
// da (upstream, compiled): (n) => n === 1 ? "deltager" : "deltagere"
// en (upstream, compiled): (n) => n === 1 ? "attendee" : "attendees"
// kl (upstream, compiled): (n) => n === 1 ? "peqataasoq" : "peqataasut"
String _daAttendee(num n) => n == 1 ? 'deltager' : 'deltagere';
String _enAttendee(num n) => n == 1 ? 'attendee' : 'attendees';
String _klAttendee(num n) => n == 1 ? 'peqataasoq' : 'peqataasut';

// ---- format.interested ----
// da (upstream, compiled): (n) => n === 1 ? "interesseret" : "interesserede"
// en (upstream, compiled): () => "interested"
// kl (upstream, compiled): (n) => n === 1 ? "soqutiginnittoq" : "soqutiginnittut"
String _daInterested(num n) => n == 1 ? 'interesseret' : 'interesserede';
String _enInterested(num n) => 'interested';
String _klInterested(num n) => n == 1 ? 'soqutiginnittoq' : 'soqutiginnittut';

// ---- format.subGroup ----
// da (upstream, compiled): (n) => n === 1 ? "undergruppe" : "undergrupper"
// en (upstream, compiled): (n) => n === 1 ? "subgroup" : "subgroups"
// kl (upstream, compiled): () => "eqimattat ataaniittut"
String _daSubGroup(num n) => n == 1 ? 'undergruppe' : 'undergrupper';
String _enSubGroup(num n) => n == 1 ? 'subgroup' : 'subgroups';
String _klSubGroup(num n) => 'eqimattat ataaniittut';

// ---- format.comment ----
// da (upstream, compiled): (n) => n === 1 ? "kommentar" : "kommentarer"
// en (upstream, compiled): (n) => n === 1 ? "comment" : "comments"
// kl (upstream, compiled): (n) => n === 1 ? "kommentar" : "kommentarer"
String _daComment(num n) => n == 1 ? 'kommentar' : 'kommentarer';
String _enComment(num n) => n == 1 ? 'comment' : 'comments';
String _klComment(num n) => n == 1 ? 'oqaaseqaat' : 'oqaaseqaatit';

// ---- format.reaction ----
// da (upstream, compiled): (n) => n === 1 ? "reaktion" : "reaktioner"
// en (upstream, compiled): (n) => n === 1 ? "reaction" : "reactions"
// kl (upstream, compiled): (n) => n === 1 ? "reaktion" : "reaktioner"
String _daReaction(num n) => n == 1 ? 'reaktion' : 'reaktioner';
String _enReaction(num n) => n == 1 ? 'reaction' : 'reactions';
String _klReaction(num n) => n == 1 ? 'qisuariarneq' : 'qisuariarnerit';

// ---- format.tooLarge ----
// da (upstream, compiled): (noun, size, limitMb) => `${noun} (${size}). Gr\xE6nsen er ${limitMb} MB.`
// en (upstream, compiled): (noun, size, limitMb) => `${noun} (${size}). The limit is ${limitMb} MB.`
// kl (upstream, compiled): (noun, size, limitMb) => `${noun} (${size}). Killissaa ${limitMb} MB.`
String _daTooLarge(String noun, String size, num limitMb) =>
    '$noun ($size). Grænsen er $limitMb MB.';
String _enTooLarge(String noun, String size, num limitMb) =>
    '$noun ($size). The limit is $limitMb MB.';
String _klTooLarge(String noun, String size, num limitMb) =>
    '$noun ($size). Killissaa $limitMb MB.';

// ---- format.municipality ----
// da (upstream, compiled): (name) => name === "K\xF8benhavn" ? "K\xF8benhavns Kommune" : `${name} Kommune`
// en (upstream, compiled): (name) => `${name} Municipality`
// kl (upstream, compiled): (name) => name === "K\xF8benhavn" ? "K\xF8benhavnip kommunia" : `${name} Kommune`
String _daMunicipality(String name) =>
    name == 'København' ? 'Københavns Kommune' : '$name Kommune';
String _enMunicipality(String name) => '$name Municipality';
String _klMunicipality(String name) =>
    name == 'København' ? 'Københavnip kommunia' : '$name Kommune';
