// HAND-WRITTEN Dart ports of the function messages in cComments.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_comments.dart';

typedef CCommentsGapCommentsFn = String Function(Object? a0);
typedef CCommentsGapRepliesFn = String Function(Object? a0);
typedef CCommentsGapEarlierFn = String Function(Object? a0);
typedef CCommentsNewSinceFn = String Function(Object? a0);
typedef CCommentsNewCommentsArrivedFn = String Function(Object? a0);
typedef CCommentsCommentsHeadingFn = String Function(Object? a0);
typedef CCommentsActionsForFn = String Function(Object? a0);
typedef CCommentsRepliesFn = String Function(Object? a0);

// ---- cComments.gapComments ----
// da (upstream, compiled): (n) => `${n} kommentar${n === 1 ? "" : "er"}`
// en (upstream, compiled): (n) => `${n} ${n === 1 ? "comment" : "comments"}`
// kl (upstream, compiled): (n) => n === 1 ? "oqaaseqaat 1" : `oqaaseqaatit ${n}`
String _daGapComments(Object? a0) => todoMessage('cComments.gapComments', [a0]);
String _enGapComments(Object? a0) => todoMessage('cComments.gapComments', [a0]);
String _klGapComments(Object? a0) => todoMessage('cComments.gapComments', [a0]);

// ---- cComments.gapReplies ----
// da (upstream, compiled): (n) => `Vis svar (${n})`
// en (upstream, compiled): (n) => `Show replies (${n})`
// kl (upstream, compiled): (n) => `Akissutit takukkit (${n})`
String _daGapReplies(Object? a0) => todoMessage('cComments.gapReplies', [a0]);
String _enGapReplies(Object? a0) => todoMessage('cComments.gapReplies', [a0]);
String _klGapReplies(Object? a0) => todoMessage('cComments.gapReplies', [a0]);

// ---- cComments.gapEarlier ----
// da (upstream, compiled): (n) => `Vis ${n} tidligere kommentar${n === 1 ? "" : "er"}`
// en (upstream, compiled): (n) => `Show ${n} earlier ${n === 1 ? "comment" : "comments"}`
// kl (upstream, compiled): (n) => n === 1 ? "Takutiguk siuliani oqaaseqaat 1" : `Takutikkit siuliani oqaaseqaatit ${n}`
String _daGapEarlier(Object? a0) => todoMessage('cComments.gapEarlier', [a0]);
String _enGapEarlier(Object? a0) => todoMessage('cComments.gapEarlier', [a0]);
String _klGapEarlier(Object? a0) => todoMessage('cComments.gapEarlier', [a0]);

// ---- cComments.newSince ----
// da (upstream, compiled): (n) => `${n} ${n === 1 ? "ny" : "nye"}`
// en (upstream, compiled): (n) => `${n} new`
// kl (upstream, compiled): (n) => n === 1 ? "nutaaq 1" : `nutaat ${n}`
String _daNewSince(Object? a0) => todoMessage('cComments.newSince', [a0]);
String _enNewSince(Object? a0) => todoMessage('cComments.newSince', [a0]);
String _klNewSince(Object? a0) => todoMessage('cComments.newSince', [a0]);

// ---- cComments.newCommentsArrived ----
// da (upstream, compiled): (n) => n === 1 ? "1 ny kommentar" : `${n} nye kommentarer`
// en (upstream, compiled): (n) => n === 1 ? "1 new comment" : `${n} new comments`
// kl (upstream, compiled): (n) => n === 1 ? "Oqaaseqaat nutaaq 1" : `Oqaaseqaatit nutaat ${n}`
String _daNewCommentsArrived(Object? a0) => todoMessage('cComments.newCommentsArrived', [a0]);
String _enNewCommentsArrived(Object? a0) => todoMessage('cComments.newCommentsArrived', [a0]);
String _klNewCommentsArrived(Object? a0) => todoMessage('cComments.newCommentsArrived', [a0]);

// ---- cComments.commentsHeading ----
// da (upstream, compiled): (n) => `Kommentarer (${n})`
// en (upstream, compiled): (n) => `Comments (${n})`
// kl (upstream, compiled): (n) => `Oqaaseqaatit (${n})`
String _daCommentsHeading(Object? a0) => todoMessage('cComments.commentsHeading', [a0]);
String _enCommentsHeading(Object? a0) => todoMessage('cComments.commentsHeading', [a0]);
String _klCommentsHeading(Object? a0) => todoMessage('cComments.commentsHeading', [a0]);

// ---- cComments.actionsFor ----
// da (upstream, compiled): (name) => `Handlinger for kommentar fra ${name}`
// en (upstream, compiled): (name) => `Actions for comment by ${name}`
// kl (upstream, compiled): (name) => `${name}: oqaaseqaammut iliuutsit`
String _daActionsFor(Object? a0) => todoMessage('cComments.actionsFor', [a0]);
String _enActionsFor(Object? a0) => todoMessage('cComments.actionsFor', [a0]);
String _klActionsFor(Object? a0) => todoMessage('cComments.actionsFor', [a0]);

// ---- cComments.replies ----
// da (upstream, compiled): (n) => `${n} svar`
// en (upstream, compiled): (n) => n === 1 ? "1 reply" : `${n} replies`
// kl (upstream, compiled): (n) => n === 1 ? "akissut 1" : `akissutit ${n}`
String _daReplies(Object? a0) => todoMessage('cComments.replies', [a0]);
String _enReplies(Object? a0) => todoMessage('cComments.replies', [a0]);
String _klReplies(Object? a0) => todoMessage('cComments.replies', [a0]);
