// HAND-WRITTEN Dart ports of the function messages in cEvents.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_events.dart';

typedef CEventsMonthShortFn = String Function(Object? a0);
typedef CEventsPostsFn = String Function(Object? a0);
typedef CEventsSeriesRepeatsFn = String Function(Object? a0, Object? a1);
typedef CEventsMoreDatesFn = String Function(Object? a0);
typedef CEventsRepeatCappedFn = String Function(Object? a0);
typedef CEventsSignupJoinsGroupFn = String Function(Object? a0);
typedef CEventsMapOfFn = String Function(Object? a0);

// ---- cEvents.monthShort ----
// da (upstream, compiled): (month) => MONTHS_SHORT_DA[month]
// en (upstream, compiled): (month) => MONTHS_SHORT_EN[month]
// kl (upstream, compiled): (month) => MONTHS_SHORT_KL[month]
String _daMonthShort(Object? a0) => todoMessage('cEvents.monthShort', [a0]);
String _enMonthShort(Object? a0) => todoMessage('cEvents.monthShort', [a0]);
String _klMonthShort(Object? a0) => todoMessage('cEvents.monthShort', [a0]);

// ---- cEvents.posts ----
// da (upstream, compiled): (n) => `${n} opslag`
// en (upstream, compiled): (n) => `${n} post${n !== 1 ? "s" : ""}`
// kl (upstream, compiled): (n) => n === 1 ? "allagarsiussaq 1" : `allagarsiussat ${n}`
String _daPosts(Object? a0) => todoMessage('cEvents.posts', [a0]);
String _enPosts(Object? a0) => todoMessage('cEvents.posts', [a0]);
String _klPosts(Object? a0) => todoMessage('cEvents.posts', [a0]);

// ---- cEvents.seriesRepeats ----
// da (upstream, compiled): (repeat, until) => `Gentages ${repeat === "monthly" ? "hver m\xE5ned" : repeat === "biweekly" ? "hver 2. uge" : repeat === "triweekly" ? "hver 3. uge" : "hver uge"} til ${until}`
// en (upstream, compiled): (repeat, until) => `Repeats ${repeat === "monthly" ? "every month" : repeat === "biweekly" ? "every 2 weeks" : repeat === "triweekly" ? "every 3 weeks" : "every week"} until ${until}`
// kl (upstream, compiled): (repeat, until) => `${repeat === "monthly" ? "Qaammammut ataasiarluni" : repeat === "biweekly" ? "Sapaatip akunnerini 2-ni ataasiarluni" : repeat === "triweekly" ? "Sapaatip akunnerini 3-ni ataasiarluni" : "Sapaatip akunnerani ataasiarluni"} uteqqittarpoq, ${until} tikillugu`
String _daSeriesRepeats(Object? a0, Object? a1) => todoMessage('cEvents.seriesRepeats', [a0, a1]);
String _enSeriesRepeats(Object? a0, Object? a1) => todoMessage('cEvents.seriesRepeats', [a0, a1]);
String _klSeriesRepeats(Object? a0, Object? a1) => todoMessage('cEvents.seriesRepeats', [a0, a1]);

// ---- cEvents.moreDates ----
// da (upstream, compiled): (n) => `+${n} flere ${n === 1 ? "dato" : "datoer"}`
// en (upstream, compiled): (n) => `+${n} more ${n === 1 ? "date" : "dates"}`
// kl (upstream, compiled): (n) => `+${n} allat`
String _daMoreDates(Object? a0) => todoMessage('cEvents.moreDates', [a0]);
String _enMoreDates(Object? a0) => todoMessage('cEvents.moreDates', [a0]);
String _klMoreDates(Object? a0) => todoMessage('cEvents.moreDates', [a0]);

// ---- cEvents.repeatCapped ----
// da (upstream, compiled): (max) => `Serien stopper ved ${max} datoer.`
// en (upstream, compiled): (max) => `The series stops at ${max} dates.`
// kl (upstream, compiled): (max) => `Nangeqattaartoq ${klNum(max, "-p", "-ip")} ulluini unissaaq.`
String _daRepeatCapped(Object? a0) => todoMessage('cEvents.repeatCapped', [a0]);
String _enRepeatCapped(Object? a0) => todoMessage('cEvents.repeatCapped', [a0]);
String _klRepeatCapped(Object? a0) => todoMessage('cEvents.repeatCapped', [a0]);

// ---- cEvents.signupJoinsGroup ----
// da (upstream, compiled): (group) => `Tilmeldte bliver ogs\xE5 medlem af ${group}`
// en (upstream, compiled): (group) => `People who sign up also join ${group}`
// kl (upstream, compiled): (group) => `Nalunaartut aamma ${klCase(group, "-mut", "-imut")} ilaasortanngussapput`
String _daSignupJoinsGroup(Object? a0) => todoMessage('cEvents.signupJoinsGroup', [a0]);
String _enSignupJoinsGroup(Object? a0) => todoMessage('cEvents.signupJoinsGroup', [a0]);
String _klSignupJoinsGroup(Object? a0) => todoMessage('cEvents.signupJoinsGroup', [a0]);

// ---- cEvents.mapOf ----
// da (upstream, compiled): (address) => `Kort over ${address}`
// en (upstream, compiled): (address) => `Map of ${address}`
// kl (upstream, compiled): (address) => `${klCase(address, "-mi", "-imi")} nunap assinga`
String _daMapOf(Object? a0) => todoMessage('cEvents.mapOf', [a0]);
String _enMapOf(Object? a0) => todoMessage('cEvents.mapOf', [a0]);
String _klMapOf(Object? a0) => todoMessage('cEvents.mapOf', [a0]);
