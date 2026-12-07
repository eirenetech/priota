// HAND-WRITTEN Dart ports of the function messages in dmsReport.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_report.dart';

typedef DmsReportAlreadyReportedFn = String Function(Object? a0);
typedef DmsReportAboutToReportFn = String Function(Object? a0);
typedef DmsReportAdminsSeeFn = String Function(Object? a0);
typedef DmsReportNothingToReportFn = String Function(Object? a0);
typedef DmsReportStaffSeeFn = String Function(Object? a0);

// ---- dmsReport.alreadyReported ----
// da (upstream, compiled): (name) => `Anmeldt \u2713. Du har allerede anmeldt ${name ?? "personen"} i denne samtale.`
// en (upstream, compiled): (name) => `Reported \u2713. You've already reported ${name ?? "this person"} in this conversation.`
// kl (upstream, compiled): (name) => `Nalunaarutigineqarpoq \u2713. ${name ?? "Inuk"} oqaloqatigiinnermi matumani nalunaarutigereerpat.`
String _daAlreadyReported(Object? a0) => todoMessage('dmsReport.alreadyReported', [a0]);
String _enAlreadyReported(Object? a0) => todoMessage('dmsReport.alreadyReported', [a0]);
String _klAlreadyReported(Object? a0) => todoMessage('dmsReport.alreadyReported', [a0]);

// ---- dmsReport.aboutToReport ----
// da (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er ved at anmelde ", name, "." ] })
// en (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You are about to report ", name, "." ] })
// kl (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ name, " nalunaarutigilerpat." ] })
String _daAboutToReport(Object? a0) => todoMessage('dmsReport.aboutToReport', [a0]);
String _enAboutToReport(Object? a0) => todoMessage('dmsReport.aboutToReport', [a0]);
String _klAboutToReport(Object? a0) => todoMessage('dmsReport.aboutToReport', [a0]);

// ---- dmsReport.adminsSee ----
// da (upstream, compiled): (name) => `Gruppens administratorer ser kun de beskeder, ${name ?? "personen"} har sendt dig. Resten af samtalen er privat.`
// en (upstream, compiled): (name) => `The group's admins only see the messages ${name ?? "this person"} has sent you. The rest of the conversation is private.`
// kl (upstream, compiled): (name) => `Eqimattami aqutsisut oqariartuutit ${name ? `${klCase(name, "-p", "-ip")}` : "inuup"} ilinnut nassiussai kisiisa takusinnaavaat. Oqaloqatigiinnerup sinnerani allanut matoqqavoq.`
String _daAdminsSee(Object? a0) => todoMessage('dmsReport.adminsSee', [a0]);
String _enAdminsSee(Object? a0) => todoMessage('dmsReport.adminsSee', [a0]);
String _klAdminsSee(Object? a0) => todoMessage('dmsReport.adminsSee', [a0]);

// ---- dmsReport.nothingToReport ----
// da (upstream, compiled): (name) => `${name ?? "Personen"} har ikke skrevet noget til dig, s\xE5 der er intet at anmelde.`
// en (upstream, compiled): (name) => `${name ?? "This person"} hasn't written anything to you, so there is nothing to report.`
// kl (upstream, compiled): (name) => `${name ?? "Inuk"} ilinnut allassimanngilaq, taamaammallu nalunaarutigisassaqanngilaq.`
String _daNothingToReport(Object? a0) => todoMessage('dmsReport.nothingToReport', [a0]);
String _enNothingToReport(Object? a0) => todoMessage('dmsReport.nothingToReport', [a0]);
String _klNothingToReport(Object? a0) => todoMessage('dmsReport.nothingToReport', [a0]);

// ---- dmsReport.staffSee ----
// da (upstream, compiled): (name) => `Theta ser kun de beskeder, ${name ?? "personen"} har sendt dig. Resten af samtalen er privat.`
// en (upstream, compiled): (name) => `Theta only sees the messages ${name ?? "this person"} has sent you. The rest of the conversation is private.`
// kl (upstream, compiled): (name) => `Theta ser kun de beskeder, ${name ?? "personen"} har sendt dig. Resten af samtalen er privat.`
String _daStaffSee(Object? a0) => todoMessage('dmsReport.staffSee', [a0]);
String _enStaffSee(Object? a0) => todoMessage('dmsReport.staffSee', [a0]);
String _klStaffSee(Object? a0) => todoMessage('dmsReport.staffSee', [a0]);
