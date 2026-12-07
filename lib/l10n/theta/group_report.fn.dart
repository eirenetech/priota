// HAND-WRITTEN Dart ports of the function messages in groupReport.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_report.dart';

typedef GroupReportMoreForFn = String Function(Object? a0);
typedef GroupReportReasonFn = String Function(Object? a0);
typedef GroupReportReportedFn = String Function(Object? a0, Object? a1);

// ---- groupReport.moreFor ----
// da (upstream, compiled): (group) => `Flere muligheder for ${group}`
// en (upstream, compiled): (group) => `More options for ${group}`
// kl (upstream, compiled): (group) => `${group}: periarfissat allat`
String _daMoreFor(Object? a0) => todoMessage('groupReport.moreFor', [a0]);
String _enMoreFor(Object? a0) => todoMessage('groupReport.moreFor', [a0]);
String _klMoreFor(Object? a0) => todoMessage('groupReport.moreFor', [a0]);

// ---- groupReport.reason ----
// da (upstream, compiled): (reason) => REASON_DA[reason]
// en (upstream, compiled): (reason) => REASON_EN[reason]
// kl (upstream, compiled): (reason) => REASON_DA[reason]
String _daReason(Object? a0) => todoMessage('groupReport.reason', [a0]);
String _enReason(Object? a0) => todoMessage('groupReport.reason', [a0]);
String _klReason(Object? a0) => todoMessage('groupReport.reason', [a0]);

// ---- groupReport.reported ----
// da (upstream, compiled): (reporter, group) => `${reporter} anmeldte ${group}`
// en (upstream, compiled): (reporter, group) => `${reporter} reported ${group}`
// kl (upstream, compiled): (reporter, group) => `${reporter}: ${group} nalunaarutigaa`
String _daReported(Object? a0, Object? a1) => todoMessage('groupReport.reported', [a0, a1]);
String _enReported(Object? a0, Object? a1) => todoMessage('groupReport.reported', [a0, a1]);
String _klReported(Object? a0, Object? a1) => todoMessage('groupReport.reported', [a0, a1]);
