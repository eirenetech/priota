// HAND-WRITTEN Dart ports of the function messages in eventFaq.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_faq.dart';

typedef EventFaqQuestionOfFn = String Function(Object? a0);
typedef EventFaqAnswerOfFn = String Function(Object? a0);
typedef EventFaqMoveUpFn = String Function(Object? a0);
typedef EventFaqMoveDownFn = String Function(Object? a0);
typedef EventFaqRemoveFn = String Function(Object? a0);

// ---- eventFaq.questionOf ----
// da (upstream, compiled): (n) => `Sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n}`
String _daQuestionOf(Object? a0) => todoMessage('eventFaq.questionOf', [a0]);
String _enQuestionOf(Object? a0) => todoMessage('eventFaq.questionOf', [a0]);
String _klQuestionOf(Object? a0) => todoMessage('eventFaq.questionOf', [a0]);

// ---- eventFaq.answerOf ----
// da (upstream, compiled): (n) => `Svar p\xE5 sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Answer to question ${n}`
// kl (upstream, compiled): (n) => `Svar p\xE5 sp\xF8rgsm\xE5l ${n}`
String _daAnswerOf(Object? a0) => todoMessage('eventFaq.answerOf', [a0]);
String _enAnswerOf(Object? a0) => todoMessage('eventFaq.answerOf', [a0]);
String _klAnswerOf(Object? a0) => todoMessage('eventFaq.answerOf', [a0]);

// ---- eventFaq.moveUp ----
// da (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} op`
// en (upstream, compiled): (n) => `Move question ${n} up`
// kl (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} op`
String _daMoveUp(Object? a0) => todoMessage('eventFaq.moveUp', [a0]);
String _enMoveUp(Object? a0) => todoMessage('eventFaq.moveUp', [a0]);
String _klMoveUp(Object? a0) => todoMessage('eventFaq.moveUp', [a0]);

// ---- eventFaq.moveDown ----
// da (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} ned`
// en (upstream, compiled): (n) => `Move question ${n} down`
// kl (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} ned`
String _daMoveDown(Object? a0) => todoMessage('eventFaq.moveDown', [a0]);
String _enMoveDown(Object? a0) => todoMessage('eventFaq.moveDown', [a0]);
String _klMoveDown(Object? a0) => todoMessage('eventFaq.moveDown', [a0]);

// ---- eventFaq.remove ----
// da (upstream, compiled): (n) => `Fjern sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Remove question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n} peeruk`
String _daRemove(Object? a0) => todoMessage('eventFaq.remove', [a0]);
String _enRemove(Object? a0) => todoMessage('eventFaq.remove', [a0]);
String _klRemove(Object? a0) => todoMessage('eventFaq.remove', [a0]);
