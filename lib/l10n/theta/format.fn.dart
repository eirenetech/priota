// HAND-WRITTEN Dart ports of the function messages in format.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'format.dart';

typedef FormatMonthFn = String Function(Object? a0);
typedef FormatWeekdayFn = String Function(Object? a0);
typedef FormatFullDateFn = String Function(Object? a0, Object? a1, Object? a2, Object? a3);
typedef FormatDateAtTimeFn = String Function(Object? a0, Object? a1);
typedef FormatMonthYearFn = String Function(Object? a0, Object? a1);
typedef FormatCountFn = String Function(Object? a0, Object? a1);
typedef FormatMemberFn = String Function(Object? a0);
typedef FormatAttendeeFn = String Function(Object? a0);
typedef FormatInterestedFn = String Function(Object? a0);
typedef FormatSubGroupFn = String Function(Object? a0);
typedef FormatCommentFn = String Function(Object? a0);
typedef FormatReactionFn = String Function(Object? a0);
typedef FormatTooLargeFn = String Function(Object? a0, Object? a1, Object? a2);
typedef FormatMunicipalityFn = String Function(Object? a0);

// ---- format.month ----
// da (upstream, compiled): (month) => MONTHS_DA[month - 1]
// en (upstream, compiled): (month) => MONTHS_EN[month - 1]
// kl (upstream, compiled): (month) => MONTHS_DA[month - 1]
String _daMonth(Object? a0) => todoMessage('format.month', [a0]);
String _enMonth(Object? a0) => todoMessage('format.month', [a0]);
String _klMonth(Object? a0) => todoMessage('format.month', [a0]);

// ---- format.weekday ----
// da (upstream, compiled): (day) => DAYS_DA[day]
// en (upstream, compiled): (day) => DAYS_EN[day]
// kl (upstream, compiled): (day) => DAYS_KL[day]
String _daWeekday(Object? a0) => todoMessage('format.weekday', [a0]);
String _enWeekday(Object? a0) => todoMessage('format.weekday', [a0]);
String _klWeekday(Object? a0) => todoMessage('format.weekday', [a0]);

// ---- format.fullDate ----
// da (upstream, compiled): (weekday, day, month, year) => `${weekday} d. ${day}. ${month} ${year}`
// en (upstream, compiled): (weekday, day, month, year) => `${weekday} ${day} ${month} ${year}`
// kl (upstream, compiled): (weekday, day, month, year) => `${weekday} ${day}. ${month} ${year}`
String _daFullDate(Object? a0, Object? a1, Object? a2, Object? a3) => todoMessage('format.fullDate', [a0, a1, a2, a3]);
String _enFullDate(Object? a0, Object? a1, Object? a2, Object? a3) => todoMessage('format.fullDate', [a0, a1, a2, a3]);
String _klFullDate(Object? a0, Object? a1, Object? a2, Object? a3) => todoMessage('format.fullDate', [a0, a1, a2, a3]);

// ---- format.dateAtTime ----
// da (upstream, compiled): (date, time) => `${date} kl. ${time}`
// en (upstream, compiled): (date, time) => `${date} at ${time}`
// kl (upstream, compiled): (date, time) => `${date} nal. ${time}`
String _daDateAtTime(Object? a0, Object? a1) => todoMessage('format.dateAtTime', [a0, a1]);
String _enDateAtTime(Object? a0, Object? a1) => todoMessage('format.dateAtTime', [a0, a1]);
String _klDateAtTime(Object? a0, Object? a1) => todoMessage('format.dateAtTime', [a0, a1]);

// ---- format.monthYear ----
// da (upstream, compiled): (month, year) => `${MONTHS_DA[month - 1]} ${year}`
// en (upstream, compiled): (month, year) => `${MONTHS_EN[month - 1]} ${year}`
// kl (upstream, compiled): (month, year) => `${MONTHS_KL[month - 1]}mi ${year}-mi`
String _daMonthYear(Object? a0, Object? a1) => todoMessage('format.monthYear', [a0, a1]);
String _enMonthYear(Object? a0, Object? a1) => todoMessage('format.monthYear', [a0, a1]);
String _klMonthYear(Object? a0, Object? a1) => todoMessage('format.monthYear', [a0, a1]);

// ---- format.count ----
// da (upstream, compiled): (n, word) => `${n} ${word}`
// en (upstream, compiled): (n, word) => `${n} ${word}`
// kl (upstream, compiled): (n, word) => `${word} ${n}`
String _daCount(Object? a0, Object? a1) => todoMessage('format.count', [a0, a1]);
String _enCount(Object? a0, Object? a1) => todoMessage('format.count', [a0, a1]);
String _klCount(Object? a0, Object? a1) => todoMessage('format.count', [a0, a1]);

// ---- format.member ----
// da (upstream, compiled): (n) => n === 1 ? "medlem" : "medlemmer"
// en (upstream, compiled): (n) => n === 1 ? "member" : "members"
// kl (upstream, compiled): (n) => n === 1 ? "ilaasortaq" : "ilaasortat"
String _daMember(Object? a0) => todoMessage('format.member', [a0]);
String _enMember(Object? a0) => todoMessage('format.member', [a0]);
String _klMember(Object? a0) => todoMessage('format.member', [a0]);

// ---- format.attendee ----
// da (upstream, compiled): (n) => n === 1 ? "deltager" : "deltagere"
// en (upstream, compiled): (n) => n === 1 ? "attendee" : "attendees"
// kl (upstream, compiled): (n) => n === 1 ? "peqataasoq" : "peqataasut"
String _daAttendee(Object? a0) => todoMessage('format.attendee', [a0]);
String _enAttendee(Object? a0) => todoMessage('format.attendee', [a0]);
String _klAttendee(Object? a0) => todoMessage('format.attendee', [a0]);

// ---- format.interested ----
// da (upstream, compiled): (n) => n === 1 ? "interesseret" : "interesserede"
// en (upstream, compiled): () => "interested"
// kl (upstream, compiled): (n) => n === 1 ? "soqutiginnittoq" : "soqutiginnittut"
String _daInterested(Object? a0) => todoMessage('format.interested', [a0]);
String _enInterested(Object? a0) => todoMessage('format.interested', [a0]);
String _klInterested(Object? a0) => todoMessage('format.interested', [a0]);

// ---- format.subGroup ----
// da (upstream, compiled): (n) => n === 1 ? "undergruppe" : "undergrupper"
// en (upstream, compiled): (n) => n === 1 ? "subgroup" : "subgroups"
// kl (upstream, compiled): () => "eqimattat ataaniittut"
String _daSubGroup(Object? a0) => todoMessage('format.subGroup', [a0]);
String _enSubGroup(Object? a0) => todoMessage('format.subGroup', [a0]);
String _klSubGroup(Object? a0) => todoMessage('format.subGroup', [a0]);

// ---- format.comment ----
// da (upstream, compiled): (n) => n === 1 ? "kommentar" : "kommentarer"
// en (upstream, compiled): (n) => n === 1 ? "comment" : "comments"
// kl (upstream, compiled): (n) => n === 1 ? "kommentar" : "kommentarer"
String _daComment(Object? a0) => todoMessage('format.comment', [a0]);
String _enComment(Object? a0) => todoMessage('format.comment', [a0]);
String _klComment(Object? a0) => todoMessage('format.comment', [a0]);

// ---- format.reaction ----
// da (upstream, compiled): (n) => n === 1 ? "reaktion" : "reaktioner"
// en (upstream, compiled): (n) => n === 1 ? "reaction" : "reactions"
// kl (upstream, compiled): (n) => n === 1 ? "reaktion" : "reaktioner"
String _daReaction(Object? a0) => todoMessage('format.reaction', [a0]);
String _enReaction(Object? a0) => todoMessage('format.reaction', [a0]);
String _klReaction(Object? a0) => todoMessage('format.reaction', [a0]);

// ---- format.tooLarge ----
// da (upstream, compiled): (noun, size, limitMb) => `${noun} (${size}). Gr\xE6nsen er ${limitMb} MB.`
// en (upstream, compiled): (noun, size, limitMb) => `${noun} (${size}). The limit is ${limitMb} MB.`
// kl (upstream, compiled): (noun, size, limitMb) => `${noun} (${size}). Killissaa ${limitMb} MB.`
String _daTooLarge(Object? a0, Object? a1, Object? a2) => todoMessage('format.tooLarge', [a0, a1, a2]);
String _enTooLarge(Object? a0, Object? a1, Object? a2) => todoMessage('format.tooLarge', [a0, a1, a2]);
String _klTooLarge(Object? a0, Object? a1, Object? a2) => todoMessage('format.tooLarge', [a0, a1, a2]);

// ---- format.municipality ----
// da (upstream, compiled): (name) => name === "K\xF8benhavn" ? "K\xF8benhavns Kommune" : `${name} Kommune`
// en (upstream, compiled): (name) => `${name} Municipality`
// kl (upstream, compiled): (name) => name === "K\xF8benhavn" ? "K\xF8benhavnip kommunia" : `${name} Kommune`
String _daMunicipality(Object? a0) => todoMessage('format.municipality', [a0]);
String _enMunicipality(Object? a0) => todoMessage('format.municipality', [a0]);
String _klMunicipality(Object? a0) => todoMessage('format.municipality', [a0]);
