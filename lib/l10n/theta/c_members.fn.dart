// HAND-WRITTEN Dart ports of the function messages in cMembers.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_members.dart';

/// [count] is the number formatted for display.
typedef CMembersInTotalFn = String Function(String count);

// ---- cMembers.inTotal ----
String _daInTotal(String count) => '$count i alt';
String _enInTotal(String count) => '$count in total';
String _klInTotal(String count) => '$count katillutik';
