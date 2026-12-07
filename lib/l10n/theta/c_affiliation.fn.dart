// HAND-WRITTEN Dart ports of the function messages in cAffiliation.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_affiliation.dart';

typedef CAffiliationAdminOfParentFn = String Function(String group);
typedef CAffiliationAdminOfFn = String Function(String group);

// ---- cAffiliation.adminOfParent ----
String _daAdminOfParent(String group) => 'Administrator i overgruppen $group';
String _enAdminOfParent(String group) => 'Admin in the parent group $group';
String _klAdminOfParent(String group) =>
    'Eqimattat pingaarnerit ${klCase(group, '-mi', '-imi')} aqutsisuat';

// ---- cAffiliation.adminOf ----
String _daAdminOf(String group) => 'Administrator i $group';
String _enAdminOf(String group) => 'Admin in $group';
String _klAdminOf(String group) => '${klCase(group, '-mi', '-imi')} aqutsisoq';
