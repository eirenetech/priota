// HAND-WRITTEN Dart ports of the function messages in groupSidebarCards.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_sidebar_cards.dart';

typedef GroupSidebarCardsQuestionOfFn = String Function(Object? a0);
typedef GroupSidebarCardsAnswerOfFn = String Function(Object? a0);
typedef GroupSidebarCardsMoveUpFn = String Function(Object? a0);
typedef GroupSidebarCardsMoveDownFn = String Function(Object? a0);
typedef GroupSidebarCardsRemoveFn = String Function(Object? a0);
typedef GroupSidebarCardsEditCardFn = String Function(Object? a0);
typedef GroupSidebarCardsConfirmDeleteFn = String Function(Object? a0);

// ---- groupSidebarCards.questionOf ----
// da (upstream, compiled): (n) => `Titel p\xE5 infokort ${n}`
// en (upstream, compiled): (n) => `Title of card ${n}`
// kl (upstream, compiled): (n) => `Titel p\xE5 infokort ${n}`
String _daQuestionOf(Object? a0) => todoMessage('groupSidebarCards.questionOf', [a0]);
String _enQuestionOf(Object? a0) => todoMessage('groupSidebarCards.questionOf', [a0]);
String _klQuestionOf(Object? a0) => todoMessage('groupSidebarCards.questionOf', [a0]);

// ---- groupSidebarCards.answerOf ----
// da (upstream, compiled): (n) => `Tekst p\xE5 infokort ${n}`
// en (upstream, compiled): (n) => `Text of card ${n}`
// kl (upstream, compiled): (n) => `Tekst p\xE5 infokort ${n}`
String _daAnswerOf(Object? a0) => todoMessage('groupSidebarCards.answerOf', [a0]);
String _enAnswerOf(Object? a0) => todoMessage('groupSidebarCards.answerOf', [a0]);
String _klAnswerOf(Object? a0) => todoMessage('groupSidebarCards.answerOf', [a0]);

// ---- groupSidebarCards.moveUp ----
// da (upstream, compiled): (n) => `Flyt infokort ${n} op`
// en (upstream, compiled): (n) => `Move card ${n} up`
// kl (upstream, compiled): (n) => `Flyt infokort ${n} op`
String _daMoveUp(Object? a0) => todoMessage('groupSidebarCards.moveUp', [a0]);
String _enMoveUp(Object? a0) => todoMessage('groupSidebarCards.moveUp', [a0]);
String _klMoveUp(Object? a0) => todoMessage('groupSidebarCards.moveUp', [a0]);

// ---- groupSidebarCards.moveDown ----
// da (upstream, compiled): (n) => `Flyt infokort ${n} ned`
// en (upstream, compiled): (n) => `Move card ${n} down`
// kl (upstream, compiled): (n) => `Flyt infokort ${n} ned`
String _daMoveDown(Object? a0) => todoMessage('groupSidebarCards.moveDown', [a0]);
String _enMoveDown(Object? a0) => todoMessage('groupSidebarCards.moveDown', [a0]);
String _klMoveDown(Object? a0) => todoMessage('groupSidebarCards.moveDown', [a0]);

// ---- groupSidebarCards.remove ----
// da (upstream, compiled): (n) => `Fjern infokort ${n}`
// en (upstream, compiled): (n) => `Remove card ${n}`
// kl (upstream, compiled): (n) => `Fjern infokort ${n}`
String _daRemove(Object? a0) => todoMessage('groupSidebarCards.remove', [a0]);
String _enRemove(Object? a0) => todoMessage('groupSidebarCards.remove', [a0]);
String _klRemove(Object? a0) => todoMessage('groupSidebarCards.remove', [a0]);

// ---- groupSidebarCards.editCard ----
// da (upstream, compiled): (title) => `Redig\xE9r ${title}`
// en (upstream, compiled): (title) => `Edit ${title}`
// kl (upstream, compiled): (title) => `Redig\xE9r ${title}`
String _daEditCard(Object? a0) => todoMessage('groupSidebarCards.editCard', [a0]);
String _enEditCard(Object? a0) => todoMessage('groupSidebarCards.editCard', [a0]);
String _klEditCard(Object? a0) => todoMessage('groupSidebarCards.editCard', [a0]);

// ---- groupSidebarCards.confirmDelete ----
// da (upstream, compiled): (title) => `Slet infokortet ${title}?`
// en (upstream, compiled): (title) => `Delete the card ${title}?`
// kl (upstream, compiled): (title) => `Slet infokortet ${title}?`
String _daConfirmDelete(Object? a0) => todoMessage('groupSidebarCards.confirmDelete', [a0]);
String _enConfirmDelete(Object? a0) => todoMessage('groupSidebarCards.confirmDelete', [a0]);
String _klConfirmDelete(Object? a0) => todoMessage('groupSidebarCards.confirmDelete', [a0]);
