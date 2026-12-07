// HAND-WRITTEN Dart ports of the function messages in cDms.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_dms.dart';

typedef CDmsReportedFn = String Function(Object? a0, Object? a1);
typedef CDmsReportedAtFn = String Function(Object? a0);
typedef CDmsOnlyTheirMessagesFn = String Function(Object? a0);
typedef CDmsHandledByFn = String Function(Object? a0, Object? a1);
typedef CDmsMarkHandledOfFn = String Function(Object? a0);
typedef CDmsDismissReportOfFn = String Function(Object? a0);
typedef CDmsMarkHandledByFn = String Function(Object? a0);
typedef CDmsDismissReportByFn = String Function(Object? a0);
typedef CDmsUnreadConversationsFn = String Function(Object? a0);

// ---- cDms.reported ----
// da (upstream, compiled): (reporter, reported) => `${reporter} anmeldte ${reported}`
// en (upstream, compiled): (reporter, reported) => `${reporter} reported ${reported}`
// kl (upstream, compiled): (reporter, reported) => `${klCase(reporter, "-p", "-ip")} ${reported} nalunaarutigaa`
String _daReported(Object? a0, Object? a1) => todoMessage('cDms.reported', [a0, a1]);
String _enReported(Object? a0, Object? a1) => todoMessage('cDms.reported', [a0, a1]);
String _klReported(Object? a0, Object? a1) => todoMessage('cDms.reported', [a0, a1]);

// ---- cDms.reportedAt ----
// da (upstream, compiled): (when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Anmeldt ", when ] })
// en (upstream, compiled): (when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Reported ", when ] })
// kl (upstream, compiled): (when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Nalunaarutigineqarpoq ", when ] })
String _daReportedAt(Object? a0) => todoMessage('cDms.reportedAt', [a0]);
String _enReportedAt(Object? a0) => todoMessage('cDms.reportedAt', [a0]);
String _klReportedAt(Object? a0) => todoMessage('cDms.reportedAt', [a0]);

// ---- cDms.onlyTheirMessages ----
// da (upstream, compiled): (name) => `Du ser kun de beskeder, ${name} har sendt. Resten af samtalen er privat.`
// en (upstream, compiled): (name) => `You only see the messages ${name} sent. The rest of the conversation is private.`
// kl (upstream, compiled): (name) => `Oqariartuutit ${klCase(name, "-p", "-ip")} nassiussai kisiisa takuatit. Oqaloqatigiinnerup sinnera allanut matoqqavoq.`
String _daOnlyTheirMessages(Object? a0) => todoMessage('cDms.onlyTheirMessages', [a0]);
String _enOnlyTheirMessages(Object? a0) => todoMessage('cDms.onlyTheirMessages', [a0]);
String _klOnlyTheirMessages(Object? a0) => todoMessage('cDms.onlyTheirMessages', [a0]);

// ---- cDms.handledBy ----
// da (upstream, compiled): (name, when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Behandlet af ", name, when && /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ " ", when ] }) ] })
// en (upstream, compiled): (name, when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Handled by ", name, when && /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ " ", when ] }) ] })
// kl (upstream, compiled): (name, when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Sullissisoq: ", name, when && /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ " ", when ] }) ] })
String _daHandledBy(Object? a0, Object? a1) => todoMessage('cDms.handledBy', [a0, a1]);
String _enHandledBy(Object? a0, Object? a1) => todoMessage('cDms.handledBy', [a0, a1]);
String _klHandledBy(Object? a0, Object? a1) => todoMessage('cDms.handledBy', [a0, a1]);

// ---- cDms.markHandledOf ----
// da (upstream, compiled): (name) => `Mark\xE9r anmeldelsen af ${name} som behandlet`
// en (upstream, compiled): (name) => `Mark the report about ${name} as handled`
// kl (upstream, compiled): (name) => `Suliarineqareersutut nalunaaqutseruk: ${klCase(name, "-p", "-ip")} nalunaarutigineqarnera`
String _daMarkHandledOf(Object? a0) => todoMessage('cDms.markHandledOf', [a0]);
String _enMarkHandledOf(Object? a0) => todoMessage('cDms.markHandledOf', [a0]);
String _klMarkHandledOf(Object? a0) => todoMessage('cDms.markHandledOf', [a0]);

// ---- cDms.dismissReportOf ----
// da (upstream, compiled): (name) => `Afvis anmeldelsen af ${name}`
// en (upstream, compiled): (name) => `Dismiss the report about ${name}`
// kl (upstream, compiled): (name) => `Nalunaarutiginninneq itigartiguk: ${klCase(name, "-p", "-ip")} nalunaarutigineqarnera`
String _daDismissReportOf(Object? a0) => todoMessage('cDms.dismissReportOf', [a0]);
String _enDismissReportOf(Object? a0) => todoMessage('cDms.dismissReportOf', [a0]);
String _klDismissReportOf(Object? a0) => todoMessage('cDms.dismissReportOf', [a0]);

// ---- cDms.markHandledBy ----
// da (upstream, compiled): (name) => `Mark\xE9r ${daGenitive(name)} anmeldelse som behandlet`
// en (upstream, compiled): (name) => `Mark ${name}'s report as handled`
// kl (upstream, compiled): (name) => `Suliarineqareersutut nalunaaqutseruk: ${klCase(name, "-p", "-ip")} nalunaarutiginninnera`
String _daMarkHandledBy(Object? a0) => todoMessage('cDms.markHandledBy', [a0]);
String _enMarkHandledBy(Object? a0) => todoMessage('cDms.markHandledBy', [a0]);
String _klMarkHandledBy(Object? a0) => todoMessage('cDms.markHandledBy', [a0]);

// ---- cDms.dismissReportBy ----
// da (upstream, compiled): (name) => `Afvis ${daGenitive(name)} anmeldelse`
// en (upstream, compiled): (name) => `Dismiss ${name}'s report`
// kl (upstream, compiled): (name) => `Nalunaarutiginninneq itigartiguk: ${klCase(name, "-p", "-ip")} nalunaarutiginninnera`
String _daDismissReportBy(Object? a0) => todoMessage('cDms.dismissReportBy', [a0]);
String _enDismissReportBy(Object? a0) => todoMessage('cDms.dismissReportBy', [a0]);
String _klDismissReportBy(Object? a0) => todoMessage('cDms.dismissReportBy', [a0]);

// ---- cDms.unreadConversations ----
// da (upstream, compiled): (n) => `${n} ul\xE6ste samtaler`
// en (upstream, compiled): (n) => n === 1 ? "1 unread conversation" : `${n} unread conversations`
// kl (upstream, compiled): (n) => n === 1 ? "Oqaloqatigiinneq 1 atuarneqanngitsoq" : `Oqaloqatigiinnerit ${n} atuarneqanngitsut`
String _daUnreadConversations(Object? a0) => todoMessage('cDms.unreadConversations', [a0]);
String _enUnreadConversations(Object? a0) => todoMessage('cDms.unreadConversations', [a0]);
String _klUnreadConversations(Object? a0) => todoMessage('cDms.unreadConversations', [a0]);
