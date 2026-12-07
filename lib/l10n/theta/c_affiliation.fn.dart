// HAND-WRITTEN Dart ports of the function messages in cAffiliation.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_affiliation.dart';

typedef CAffiliationAdminOfParentFn = String Function(Object? a0);
typedef CAffiliationAdminOfFn = String Function(Object? a0);

// ---- cAffiliation.adminOfParent ----
// da (upstream, compiled): (group) => `Administrator i overgruppen ${group}`
// en (upstream, compiled): (group) => `Admin in the parent group ${group}`
// kl (upstream, compiled): (group) => `Eqimattat pingaarnerit ${klCase(group, "-mi", "-imi")} aqutsisuat`
String _daAdminOfParent(Object? a0) => todoMessage('cAffiliation.adminOfParent', [a0]);
String _enAdminOfParent(Object? a0) => todoMessage('cAffiliation.adminOfParent', [a0]);
String _klAdminOfParent(Object? a0) => todoMessage('cAffiliation.adminOfParent', [a0]);

// ---- cAffiliation.adminOf ----
// da (upstream, compiled): (group) => `Administrator i ${group}`
// en (upstream, compiled): (group) => `Admin in ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mi", "-imi")} aqutsisoq`
String _daAdminOf(Object? a0) => todoMessage('cAffiliation.adminOf', [a0]);
String _enAdminOf(Object? a0) => todoMessage('cAffiliation.adminOf', [a0]);
String _klAdminOf(Object? a0) => todoMessage('cAffiliation.adminOf', [a0]);
