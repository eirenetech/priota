// HAND-WRITTEN Dart ports of the function messages in groupReport.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_report.dart';

// `GroupReportReason` (lib/api/groupReports.ts): spam, hateful, impersonation, other.
const _reasonDa = {
  'spam': 'Spam eller svindel',
  'hateful': 'Hadefuldt eller ulovligt indhold',
  'impersonation': 'Udgiver sig for at være en anden',
  'other': 'Andet',
};
const _reasonEn = {
  'spam': 'Spam or scam',
  'hateful': 'Hateful or illegal content',
  'impersonation': 'Pretending to be someone else',
  'other': 'Something else',
};
// Unreviewed Greenlandic (OSO-1527)
const _reasonKl = {
  'spam': 'Spam imaluunniit peqquserlunneq',
  'hateful': 'Uumissuineq imaluunniit inatsisinut unioqqutitsineq',
  'impersonation': 'Allatut inunngorsaarneq',
  'other': 'Allat',
};

typedef GroupReportMoreForFn = String Function(String group);
typedef GroupReportReasonFn = String Function(String reason);
typedef GroupReportReportedFn = String Function(String reporter, String group);

// ---- groupReport.moreFor ----
// da (upstream, compiled): (group) => `Flere muligheder for ${group}`
// en (upstream, compiled): (group) => `More options for ${group}`
// kl (upstream, compiled): (group) => `${group}: periarfissat allat`
String _daMoreFor(String group) => 'Flere muligheder for $group';
String _enMoreFor(String group) => 'More options for $group';
String _klMoreFor(String group) => '$group: periarfissat allat';

// ---- groupReport.reason ----
// da (upstream, compiled): (reason) => REASON_DA[reason]
// en (upstream, compiled): (reason) => REASON_EN[reason]
// kl (upstream, compiled): (reason) => REASON_DA[reason]
String _daReason(String reason) => _reasonDa[reason] ?? reason;
String _enReason(String reason) => _reasonEn[reason] ?? reason;
String _klReason(String reason) => _reasonKl[reason] ?? reason;

// ---- groupReport.reported ----
// da (upstream, compiled): (reporter, group) => `${reporter} anmeldte ${group}`
// en (upstream, compiled): (reporter, group) => `${reporter} reported ${group}`
// kl (upstream, compiled): (reporter, group) => `${reporter}: ${group} nalunaarutigaa`
String _daReported(String reporter, String group) =>
    '$reporter anmeldte $group';
String _enReported(String reporter, String group) =>
    '$reporter reported $group';
String _klReported(String reporter, String group) =>
    '$reporter: $group nalunaarutigaa';
