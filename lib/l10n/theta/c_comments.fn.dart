// HAND-WRITTEN Dart ports of the function messages in cComments.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_comments.dart';

typedef CCommentsGapCommentsFn = String Function(num n);
typedef CCommentsGapRepliesFn = String Function(num n);
typedef CCommentsGapEarlierFn = String Function(num n);
typedef CCommentsNewSinceFn = String Function(num n);
typedef CCommentsNewCommentsArrivedFn = String Function(num n);
typedef CCommentsCommentsHeadingFn = String Function(num n);
typedef CCommentsActionsForFn = String Function(String name);
typedef CCommentsRepliesFn = String Function(num n);

// ---- cComments.gapComments ----
String _daGapComments(num n) => '$n kommentar${n == 1 ? '' : 'er'}';
String _enGapComments(num n) => '$n ${n == 1 ? 'comment' : 'comments'}';
String _klGapComments(num n) => n == 1 ? 'oqaaseqaat 1' : 'oqaaseqaatit $n';

// ---- cComments.gapReplies ----
String _daGapReplies(num n) => 'Vis svar ($n)';
String _enGapReplies(num n) => 'Show replies ($n)';
String _klGapReplies(num n) => 'Akissutit takukkit ($n)';

// ---- cComments.gapEarlier ----
String _daGapEarlier(num n) =>
    'Vis $n tidligere kommentar${n == 1 ? '' : 'er'}';
String _enGapEarlier(num n) =>
    'Show $n earlier ${n == 1 ? 'comment' : 'comments'}';
String _klGapEarlier(num n) => n == 1
    ? 'Takutiguk siuliani oqaaseqaat 1'
    : 'Takutikkit siuliani oqaaseqaatit $n';

// ---- cComments.newSince ----
String _daNewSince(num n) => '$n ${n == 1 ? 'ny' : 'nye'}';
String _enNewSince(num n) => '$n new';
String _klNewSince(num n) => n == 1 ? 'nutaaq 1' : 'nutaat $n';

// ---- cComments.newCommentsArrived ----
String _daNewCommentsArrived(num n) =>
    n == 1 ? '1 ny kommentar' : '$n nye kommentarer';
String _enNewCommentsArrived(num n) =>
    n == 1 ? '1 new comment' : '$n new comments';
String _klNewCommentsArrived(num n) =>
    n == 1 ? 'Oqaaseqaat nutaaq 1' : 'Oqaaseqaatit nutaat $n';

// ---- cComments.commentsHeading ----
String _daCommentsHeading(num n) => 'Kommentarer ($n)';
String _enCommentsHeading(num n) => 'Comments ($n)';
String _klCommentsHeading(num n) => 'Oqaaseqaatit ($n)';

// ---- cComments.actionsFor ----
String _daActionsFor(String name) => 'Handlinger for kommentar fra $name';
String _enActionsFor(String name) => 'Actions for comment by $name';
String _klActionsFor(String name) => '$name: oqaaseqaammut iliuutsit';

// ---- cComments.replies ----
String _daReplies(num n) => '$n svar';
String _enReplies(num n) => n == 1 ? '1 reply' : '$n replies';
String _klReplies(num n) => n == 1 ? 'akissut 1' : 'akissutit $n';
