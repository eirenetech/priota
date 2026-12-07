// HAND-WRITTEN Dart ports of the function messages in cGroupTree.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_tree.dart';

typedef CGroupTreeFoldInFn = String Function(Object? a0);
typedef CGroupTreeFoldOutFn = String Function(Object? a0);

// ---- cGroupTree.foldIn ----
// da (upstream, compiled): (name) => `Fold undergrupperne i ${name} ind`
// en (upstream, compiled): (name) => `Collapse the subgroups of ${name}`
// kl (upstream, compiled): (name) => `Fold undergrupperne i ${name} ind`
String _daFoldIn(Object? a0) => todoMessage('cGroupTree.foldIn', [a0]);
String _enFoldIn(Object? a0) => todoMessage('cGroupTree.foldIn', [a0]);
String _klFoldIn(Object? a0) => todoMessage('cGroupTree.foldIn', [a0]);

// ---- cGroupTree.foldOut ----
// da (upstream, compiled): (name) => `Fold undergrupperne i ${name} ud`
// en (upstream, compiled): (name) => `Expand the subgroups of ${name}`
// kl (upstream, compiled): (name) => `Fold undergrupperne i ${name} ud`
String _daFoldOut(Object? a0) => todoMessage('cGroupTree.foldOut', [a0]);
String _enFoldOut(Object? a0) => todoMessage('cGroupTree.foldOut', [a0]);
String _klFoldOut(Object? a0) => todoMessage('cGroupTree.foldOut', [a0]);
