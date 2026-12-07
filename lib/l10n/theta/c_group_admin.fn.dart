// HAND-WRITTEN Dart ports of the function messages in cGroupAdmin.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_admin.dart';

typedef CGroupAdminOverviewTitleFn = String Function(Object? a0);
typedef CGroupAdminWaitingFn = String Function(Object? a0);

// ---- cGroupAdmin.overviewTitle ----
// da (upstream, compiled): (group) => `Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Administration \xB7 ${group}`
String _daOverviewTitle(Object? a0) => todoMessage('cGroupAdmin.overviewTitle', [a0]);
String _enOverviewTitle(Object? a0) => todoMessage('cGroupAdmin.overviewTitle', [a0]);
String _klOverviewTitle(Object? a0) => todoMessage('cGroupAdmin.overviewTitle', [a0]);

// ---- cGroupAdmin.waiting ----
// da (upstream, compiled): (n) => `${n} venter`
// en (upstream, compiled): (n) => `${n} waiting`
// kl (upstream, compiled): (n) => `Utaqqisut ${n}`
String _daWaiting(Object? a0) => todoMessage('cGroupAdmin.waiting', [a0]);
String _enWaiting(Object? a0) => todoMessage('cGroupAdmin.waiting', [a0]);
String _klWaiting(Object? a0) => todoMessage('cGroupAdmin.waiting', [a0]);
