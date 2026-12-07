// HAND-WRITTEN Dart ports of the function messages in eventFaq.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_faq.dart';

typedef EventFaqQuestionOfFn = String Function(num n);
typedef EventFaqAnswerOfFn = String Function(num n);
typedef EventFaqMoveUpFn = String Function(num n);
typedef EventFaqMoveDownFn = String Function(num n);
typedef EventFaqRemoveFn = String Function(num n);

// ---- eventFaq.questionOf ----
// da (upstream, compiled): (n) => `Sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n}`
String _daQuestionOf(num n) => "Spørgsmål $n";
String _enQuestionOf(num n) => "Question $n";
String _klQuestionOf(num n) => "Apeqqut $n";

// ---- eventFaq.answerOf ----
// da (upstream, compiled): (n) => `Svar p\xE5 sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Answer to question ${n}`
// kl (upstream, compiled): (n) => `Svar p\xE5 sp\xF8rgsm\xE5l ${n}`
String _daAnswerOf(num n) => "Svar på spørgsmål $n";
String _enAnswerOf(num n) => "Answer to question $n";
String _klAnswerOf(num n) => "Apeqqummut $n-mut akissut";

// ---- eventFaq.moveUp ----
// da (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} op`
// en (upstream, compiled): (n) => `Move question ${n} up`
// kl (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} op`
String _daMoveUp(num n) => "Flyt spørgsmål $n op";
String _enMoveUp(num n) => "Move question $n up";
String _klMoveUp(num n) => "Apeqqut $n qummut nuuguk";

// ---- eventFaq.moveDown ----
// da (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} ned`
// en (upstream, compiled): (n) => `Move question ${n} down`
// kl (upstream, compiled): (n) => `Flyt sp\xF8rgsm\xE5l ${n} ned`
String _daMoveDown(num n) => "Flyt spørgsmål $n ned";
String _enMoveDown(num n) => "Move question $n down";
String _klMoveDown(num n) => "Apeqqut $n ammut nuuguk";

// ---- eventFaq.remove ----
// da (upstream, compiled): (n) => `Fjern sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Remove question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n} peeruk`
String _daRemove(num n) => "Fjern spørgsmål $n";
String _enRemove(num n) => "Remove question $n";
String _klRemove(num n) => "Apeqqut $n peeruk";
