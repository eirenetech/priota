// HAND-WRITTEN Dart ports of the function messages in cSearch.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_search.dart';

typedef CSearchInGroupFn = String Function(String group);
typedef CSearchPostInGroupFn = String Function(String group);
typedef CSearchCommentInGroupFn = String Function(String group);
typedef CSearchCommentOnFn = String Function(String post);
typedef CSearchSharedGroupsFn = String Function(num n);

// ---- cSearch.inGroup ----
String _daInGroup(String group) => 'i $group';
String _enInGroup(String group) => 'in $group';
String _klInGroup(String group) => klCase(group, '-mi', '-imi');

// ---- cSearch.postInGroup ----
String _daPostInGroup(String group) => 'Opslag i $group';
String _enPostInGroup(String group) => 'Post in $group';
String _klPostInGroup(String group) =>
    'Allagarsiussaq ${klCase(group, '-mi', '-imi')}';

// ---- cSearch.commentInGroup ----
String _daCommentInGroup(String group) => 'Kommentar i $group';
String _enCommentInGroup(String group) => 'Comment in $group';
String _klCommentInGroup(String group) =>
    'Oqaaseqaat ${klCase(group, '-mi', '-imi')}';

// ---- cSearch.commentOn ----
String _daCommentOn(String post) => 'Kommentar til “$post”';
String _enCommentOn(String post) => 'Comment on “$post”';
// The ending goes after the closing quote: “Titel”-imut.
String _klCommentOn(String post) =>
    '“$post”${klCase(post, '-mut', '-imut').substring(post.length)} oqaaseqaat';

// ---- cSearch.sharedGroups ----
String _daSharedGroups(num n) =>
    n == 1 ? '1 fælles gruppe' : '$n fælles grupper';
String _enSharedGroups(num n) =>
    n == 1 ? '1 group in common' : '$n groups in common';
String _klSharedGroups(num n) =>
    n == 1 ? 'Eqimattaq ataatsimoorfik 1' : 'Eqimattat ataatsimoorfiit $n';
