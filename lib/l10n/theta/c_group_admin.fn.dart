// HAND-WRITTEN Dart ports of the function messages in cGroupAdmin.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_admin.dart';

typedef CGroupAdminOverviewTitleFn = String Function(String group);
typedef CGroupAdminWaitingFn = String Function(num n);

// ---- cGroupAdmin.overviewTitle ----
String _daOverviewTitle(String group) => 'Administration · $group';
String _enOverviewTitle(String group) => 'Administration · $group';
String _klOverviewTitle(String group) => 'Aqutsineq · $group';

// ---- cGroupAdmin.waiting ----
String _daWaiting(num n) => '$n venter';
String _enWaiting(num n) => '$n waiting';
String _klWaiting(num n) => 'Utaqqisut $n';
