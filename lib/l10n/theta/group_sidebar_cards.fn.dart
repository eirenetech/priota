// HAND-WRITTEN Dart ports of the function messages in groupSidebarCards.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_sidebar_cards.dart';

typedef GroupSidebarCardsQuestionOfFn = String Function(num n);
typedef GroupSidebarCardsAnswerOfFn = String Function(num n);
typedef GroupSidebarCardsMoveUpFn = String Function(num n);
typedef GroupSidebarCardsMoveDownFn = String Function(num n);
typedef GroupSidebarCardsRemoveFn = String Function(num n);
typedef GroupSidebarCardsEditCardFn = String Function(String title);
typedef GroupSidebarCardsConfirmDeleteFn = String Function(String title);

// ---- groupSidebarCards.questionOf ----
// da (upstream, compiled): (n) => `Titel p\xE5 infokort ${n}`
// en (upstream, compiled): (n) => `Title of card ${n}`
// kl (upstream, compiled): (n) => `Titel p\xE5 infokort ${n}`
String _daQuestionOf(num n) => 'Titel på infokort $n';
String _enQuestionOf(num n) => 'Title of card $n';
String _klQuestionOf(num n) => 'Allagaq $n: qulequtaq';

// ---- groupSidebarCards.answerOf ----
// da (upstream, compiled): (n) => `Tekst p\xE5 infokort ${n}`
// en (upstream, compiled): (n) => `Text of card ${n}`
// kl (upstream, compiled): (n) => `Tekst p\xE5 infokort ${n}`
String _daAnswerOf(num n) => 'Tekst på infokort $n';
String _enAnswerOf(num n) => 'Text of card $n';
String _klAnswerOf(num n) => 'Allagaq $n: imai';

// ---- groupSidebarCards.moveUp ----
// da (upstream, compiled): (n) => `Flyt infokort ${n} op`
// en (upstream, compiled): (n) => `Move card ${n} up`
// kl (upstream, compiled): (n) => `Flyt infokort ${n} op`
String _daMoveUp(num n) => 'Flyt infokort $n op';
String _enMoveUp(num n) => 'Move card $n up';
String _klMoveUp(num n) => 'Allagaq $n qummut nuuguk';

// ---- groupSidebarCards.moveDown ----
// da (upstream, compiled): (n) => `Flyt infokort ${n} ned`
// en (upstream, compiled): (n) => `Move card ${n} down`
// kl (upstream, compiled): (n) => `Flyt infokort ${n} ned`
String _daMoveDown(num n) => 'Flyt infokort $n ned';
String _enMoveDown(num n) => 'Move card $n down';
String _klMoveDown(num n) => 'Allagaq $n ammut nuuguk';

// ---- groupSidebarCards.remove ----
// da (upstream, compiled): (n) => `Fjern infokort ${n}`
// en (upstream, compiled): (n) => `Remove card ${n}`
// kl (upstream, compiled): (n) => `Fjern infokort ${n}`
String _daRemove(num n) => 'Fjern infokort $n';
String _enRemove(num n) => 'Remove card $n';
String _klRemove(num n) => 'Allagaq $n peeruk';

// ---- groupSidebarCards.editCard ----
// da (upstream, compiled): (title) => `Redig\xE9r ${title}`
// en (upstream, compiled): (title) => `Edit ${title}`
// kl (upstream, compiled): (title) => `Redig\xE9r ${title}`
String _daEditCard(String title) => 'Redigér $title';
String _enEditCard(String title) => 'Edit $title';
String _klEditCard(String title) => '$title aaqqissoruk';

// ---- groupSidebarCards.confirmDelete ----
// da (upstream, compiled): (title) => `Slet infokortet ${title}?`
// en (upstream, compiled): (title) => `Delete the card ${title}?`
// kl (upstream, compiled): (title) => `Slet infokortet ${title}?`
String _daConfirmDelete(String title) => 'Slet infokortet $title?';
String _enConfirmDelete(String title) => 'Delete the card $title?';
String _klConfirmDelete(String title) => 'Allagaq $title peerniarpiuk?';
