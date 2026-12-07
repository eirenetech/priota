// HAND-WRITTEN Dart ports of the function messages in dmsReport.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_report.dart';

typedef DmsReportAlreadyReportedFn = String Function(String? name);

/// [name] is the person's name, already set in bold by the caller.
typedef DmsReportAboutToReportFn = RichMsg Function(RichSpan name);
typedef DmsReportAdminsSeeFn = String Function(String? name);
typedef DmsReportNothingToReportFn = String Function(String? name);
typedef DmsReportStaffSeeFn = String Function(String? name);

// ---- dmsReport.alreadyReported ----
// da (upstream, compiled): (name) => `Anmeldt \u2713. Du har allerede anmeldt ${name ?? "personen"} i denne samtale.`
// en (upstream, compiled): (name) => `Reported \u2713. You've already reported ${name ?? "this person"} in this conversation.`
// kl (upstream, compiled): (name) => `Nalunaarutigineqarpoq \u2713. ${name ?? "Inuk"} oqaloqatigiinnermi matumani nalunaarutigereerpat.`
String _daAlreadyReported(String? name) =>
    'Anmeldt ✓. Du har allerede anmeldt ${name ?? 'personen'} i denne samtale.';
String _enAlreadyReported(String? name) =>
    "Reported ✓. You've already reported ${name ?? 'this person'} in this conversation.";
String _klAlreadyReported(String? name) =>
    'Nalunaarutigineqarpoq ✓. ${name ?? 'Inuk'} oqaloqatigiinnermi matumani nalunaarutigereerpat.';

// ---- dmsReport.aboutToReport ----
// da (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er ved at anmelde ", name, "." ] })
// en (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You are about to report ", name, "." ] })
// kl (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ name, " nalunaarutigilerpat." ] })
RichMsg _daAboutToReport(RichSpan name) => RichMsg([
  const RichSpan.text('Du er ved at anmelde '),
  name,
  const RichSpan.text('.'),
]);
RichMsg _enAboutToReport(RichSpan name) => RichMsg([
  const RichSpan.text('You are about to report '),
  name,
  const RichSpan.text('.'),
]);
RichMsg _klAboutToReport(RichSpan name) =>
    RichMsg([name, const RichSpan.text(' nalunaarutigilerpat.')]);

// ---- dmsReport.adminsSee ----
// da (upstream, compiled): (name) => `Gruppens administratorer ser kun de beskeder, ${name ?? "personen"} har sendt dig. Resten af samtalen er privat.`
// en (upstream, compiled): (name) => `The group's admins only see the messages ${name ?? "this person"} has sent you. The rest of the conversation is private.`
// kl (upstream, compiled): (name) => `Eqimattami aqutsisut oqariartuutit ${name ? `${klCase(name, "-p", "-ip")}` : "inuup"} ilinnut nassiussai kisiisa takusinnaavaat. Oqaloqatigiinnerup sinnerani allanut matoqqavoq.`
String _daAdminsSee(String? name) =>
    'Gruppens administratorer ser kun de beskeder, ${name ?? 'personen'} har sendt dig. Resten af samtalen er privat.';
String _enAdminsSee(String? name) =>
    "The group's admins only see the messages ${name ?? 'this person'} has sent you. The rest of the conversation is private.";
String _klAdminsSee(String? name) =>
    'Eqimattami aqutsisut oqariartuutit ${name != null && name.isNotEmpty ? klCase(name, '-p', '-ip') : 'inuup'} ilinnut nassiussai kisiisa takusinnaavaat. Oqaloqatigiinnerup sinnerani allanut matoqqavoq.';

// ---- dmsReport.nothingToReport ----
// da (upstream, compiled): (name) => `${name ?? "Personen"} har ikke skrevet noget til dig, s\xE5 der er intet at anmelde.`
// en (upstream, compiled): (name) => `${name ?? "This person"} hasn't written anything to you, so there is nothing to report.`
// kl (upstream, compiled): (name) => `${name ?? "Inuk"} ilinnut allassimanngilaq, taamaammallu nalunaarutigisassaqanngilaq.`
String _daNothingToReport(String? name) =>
    '${name ?? 'Personen'} har ikke skrevet noget til dig, så der er intet at anmelde.';
String _enNothingToReport(String? name) =>
    "${name ?? 'This person'} hasn't written anything to you, so there is nothing to report.";
String _klNothingToReport(String? name) =>
    '${name ?? 'Inuk'} ilinnut allassimanngilaq, taamaammallu nalunaarutigisassaqanngilaq.';

// ---- dmsReport.staffSee ----
// da (upstream, compiled): (name) => `Theta ser kun de beskeder, ${name ?? "personen"} har sendt dig. Resten af samtalen er privat.`
// en (upstream, compiled): (name) => `Theta only sees the messages ${name ?? "this person"} has sent you. The rest of the conversation is private.`
// kl (upstream, compiled): (name) => `Theta ser kun de beskeder, ${name ?? "personen"} har sendt dig. Resten af samtalen er privat.`
String _daStaffSee(String? name) =>
    'Theta ser kun de beskeder, ${name ?? 'personen'} har sendt dig. Resten af samtalen er privat.';
String _enStaffSee(String? name) =>
    'Theta only sees the messages ${name ?? 'this person'} has sent you. The rest of the conversation is private.';
String _klStaffSee(String? name) =>
    'Thetami oqariartuutit ${name != null && name.isNotEmpty ? klCase(name, '-p', '-ip') : 'inuup'} nassiussai kisimik takuneqartarput. Oqaloqatigiinnerup sinnera allanut matoqqasuuvoq.';
