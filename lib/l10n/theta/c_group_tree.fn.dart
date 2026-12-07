// HAND-WRITTEN Dart ports of the function messages in cGroupTree.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_tree.dart';

typedef CGroupTreeFoldInFn = String Function(String name);
typedef CGroupTreeFoldOutFn = String Function(String name);

// ---- cGroupTree.foldIn ----
String _daFoldIn(String name) => 'Fold undergrupperne i $name ind';
String _enFoldIn(String name) => 'Collapse the subgroups of $name';
String _klFoldIn(String name) => '$name: eqimattat ataaniittut isertukkit';

// ---- cGroupTree.foldOut ----
String _daFoldOut(String name) => 'Fold undergrupperne i $name ud';
String _enFoldOut(String name) => 'Expand the subgroups of $name';
String _klFoldOut(String name) => '$name: eqimattat ataaniittut takutikkit';
