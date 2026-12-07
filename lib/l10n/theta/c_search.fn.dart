// HAND-WRITTEN Dart ports of the function messages in cSearch.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_search.dart';

typedef CSearchInGroupFn = String Function(Object? a0);
typedef CSearchPostInGroupFn = String Function(Object? a0);
typedef CSearchCommentInGroupFn = String Function(Object? a0);
typedef CSearchCommentOnFn = String Function(Object? a0);
typedef CSearchSharedGroupsFn = String Function(Object? a0);

// ---- cSearch.inGroup ----
// da (upstream, compiled): (group) => `i ${group}`
// en (upstream, compiled): (group) => `in ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mi", "-imi")}`
String _daInGroup(Object? a0) => todoMessage('cSearch.inGroup', [a0]);
String _enInGroup(Object? a0) => todoMessage('cSearch.inGroup', [a0]);
String _klInGroup(Object? a0) => todoMessage('cSearch.inGroup', [a0]);

// ---- cSearch.postInGroup ----
// da (upstream, compiled): (group) => `Opslag i ${group}`
// en (upstream, compiled): (group) => `Post in ${group}`
// kl (upstream, compiled): (group) => `Allagarsiussaq ${klCase(group, "-mi", "-imi")}`
String _daPostInGroup(Object? a0) => todoMessage('cSearch.postInGroup', [a0]);
String _enPostInGroup(Object? a0) => todoMessage('cSearch.postInGroup', [a0]);
String _klPostInGroup(Object? a0) => todoMessage('cSearch.postInGroup', [a0]);

// ---- cSearch.commentInGroup ----
// da (upstream, compiled): (group) => `Kommentar i ${group}`
// en (upstream, compiled): (group) => `Comment in ${group}`
// kl (upstream, compiled): (group) => `Oqaaseqaat ${klCase(group, "-mi", "-imi")}`
String _daCommentInGroup(Object? a0) => todoMessage('cSearch.commentInGroup', [a0]);
String _enCommentInGroup(Object? a0) => todoMessage('cSearch.commentInGroup', [a0]);
String _klCommentInGroup(Object? a0) => todoMessage('cSearch.commentInGroup', [a0]);

// ---- cSearch.commentOn ----
// da (upstream, compiled): (post) => `Kommentar til \u201C${post}\u201D`
// en (upstream, compiled): (post) => `Comment on \u201C${post}\u201D`
// kl (upstream, compiled): (post) => `\u201C${post}\u201D${klCase(post, "-mut", "-imut").slice(post.length)} oqaaseqaat`
String _daCommentOn(Object? a0) => todoMessage('cSearch.commentOn', [a0]);
String _enCommentOn(Object? a0) => todoMessage('cSearch.commentOn', [a0]);
String _klCommentOn(Object? a0) => todoMessage('cSearch.commentOn', [a0]);

// ---- cSearch.sharedGroups ----
// da (upstream, compiled): (n) => n === 1 ? "1 f\xE6lles gruppe" : `${n} f\xE6lles grupper`
// en (upstream, compiled): (n) => n === 1 ? "1 group in common" : `${n} groups in common`
// kl (upstream, compiled): (n) => n === 1 ? "Eqimattaq ataatsimoorfik 1" : `Eqimattat ataatsimoorfiit ${n}`
String _daSharedGroups(Object? a0) => todoMessage('cSearch.sharedGroups', [a0]);
String _enSharedGroups(Object? a0) => todoMessage('cSearch.sharedGroups', [a0]);
String _klSharedGroups(Object? a0) => todoMessage('cSearch.sharedGroups', [a0]);
