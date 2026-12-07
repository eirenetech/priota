// HAND-WRITTEN Dart ports of the function messages in cAdmin.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_admin.dart';

typedef CAdminRequestedFn = String Function(Object? a0);
typedef CAdminViaEventSignupFn = String Function(Object? a0);
typedef CAdminRequestsHeadingFn = String Function(Object? a0);
typedef CAdminApproveNameFn = String Function(Object? a0);
typedef CAdminRejectNameFn = String Function(Object? a0);
typedef CAdminBanNameFn = String Function(Object? a0);
typedef CAdminApprovedNameFn = String Function(Object? a0);
typedef CAdminRejectedNameFn = String Function(Object? a0);
typedef CAdminBannedNameFn = String Function(Object? a0);
typedef CAdminApproveAllAskFn = String Function(Object? a0);
typedef CAdminApproveAllYesFn = String Function(Object? a0);
typedef CAdminApprovedAllFn = String Function(Object? a0);
typedef CAdminApproveAllFailedFn = String Function(Object? a0);

// ---- cAdmin.requested ----
// da (upstream, compiled): (when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Anmodet ", when ] })
// en (upstream, compiled): (when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Requested ", when ] })
// kl (upstream, compiled): (when) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ when, " qinnuigaa" ] })
String _daRequested(Object? a0) => todoMessage('cAdmin.requested', [a0]);
String _enRequested(Object? a0) => todoMessage('cAdmin.requested', [a0]);
String _klRequested(Object? a0) => todoMessage('cAdmin.requested', [a0]);

// ---- cAdmin.viaEventSignup ----
// da (upstream, compiled): (event) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "via tilmelding til ", event ] })
// en (upstream, compiled): (event) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "by signing up for ", event ] })
// kl (upstream, compiled): (event) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "via tilmelding til ", event ] })
String _daViaEventSignup(Object? a0) => todoMessage('cAdmin.viaEventSignup', [a0]);
String _enViaEventSignup(Object? a0) => todoMessage('cAdmin.viaEventSignup', [a0]);
String _klViaEventSignup(Object? a0) => todoMessage('cAdmin.viaEventSignup', [a0]);

// ---- cAdmin.requestsHeading ----
// da (upstream, compiled): (count) => `Anmodninger om medlemskab (${count})`
// en (upstream, compiled): (count) => `Membership requests (${count})`
// kl (upstream, compiled): (count) => `Anmodninger om medlemskab (${count})`
String _daRequestsHeading(Object? a0) => todoMessage('cAdmin.requestsHeading', [a0]);
String _enRequestsHeading(Object? a0) => todoMessage('cAdmin.requestsHeading', [a0]);
String _klRequestsHeading(Object? a0) => todoMessage('cAdmin.requestsHeading', [a0]);

// ---- cAdmin.approveName ----
// da (upstream, compiled): (name) => `Godkend ${name}`
// en (upstream, compiled): (name) => `Approve ${name}`
// kl (upstream, compiled): (name) => `${name} akueriuk`
String _daApproveName(Object? a0) => todoMessage('cAdmin.approveName', [a0]);
String _enApproveName(Object? a0) => todoMessage('cAdmin.approveName', [a0]);
String _klApproveName(Object? a0) => todoMessage('cAdmin.approveName', [a0]);

// ---- cAdmin.rejectName ----
// da (upstream, compiled): (name) => `Afvis ${name}`
// en (upstream, compiled): (name) => `Decline ${name}`
// kl (upstream, compiled): (name) => `${name} itigartiguk`
String _daRejectName(Object? a0) => todoMessage('cAdmin.rejectName', [a0]);
String _enRejectName(Object? a0) => todoMessage('cAdmin.rejectName', [a0]);
String _klRejectName(Object? a0) => todoMessage('cAdmin.rejectName', [a0]);

// ---- cAdmin.banName ----
// da (upstream, compiled): (name) => `Udeluk ${name}`
// en (upstream, compiled): (name) => `Ban ${name}`
// kl (upstream, compiled): (name) => `Udeluk ${name}`
String _daBanName(Object? a0) => todoMessage('cAdmin.banName', [a0]);
String _enBanName(Object? a0) => todoMessage('cAdmin.banName', [a0]);
String _klBanName(Object? a0) => todoMessage('cAdmin.banName', [a0]);

// ---- cAdmin.approvedName ----
// da (upstream, compiled): (name) => `${name} er godkendt`
// en (upstream, compiled): (name) => `${name} was approved`
// kl (upstream, compiled): (name) => `${name} er godkendt`
String _daApprovedName(Object? a0) => todoMessage('cAdmin.approvedName', [a0]);
String _enApprovedName(Object? a0) => todoMessage('cAdmin.approvedName', [a0]);
String _klApprovedName(Object? a0) => todoMessage('cAdmin.approvedName', [a0]);

// ---- cAdmin.rejectedName ----
// da (upstream, compiled): (name) => `${name} er afvist`
// en (upstream, compiled): (name) => `${name} was declined`
// kl (upstream, compiled): (name) => `${name} er afvist`
String _daRejectedName(Object? a0) => todoMessage('cAdmin.rejectedName', [a0]);
String _enRejectedName(Object? a0) => todoMessage('cAdmin.rejectedName', [a0]);
String _klRejectedName(Object? a0) => todoMessage('cAdmin.rejectedName', [a0]);

// ---- cAdmin.bannedName ----
// da (upstream, compiled): (name) => `${name} er udelukket`
// en (upstream, compiled): (name) => `${name} was banned`
// kl (upstream, compiled): (name) => `${name} er udelukket`
String _daBannedName(Object? a0) => todoMessage('cAdmin.bannedName', [a0]);
String _enBannedName(Object? a0) => todoMessage('cAdmin.bannedName', [a0]);
String _klBannedName(Object? a0) => todoMessage('cAdmin.bannedName', [a0]);

// ---- cAdmin.approveAllAsk ----
// da (upstream, compiled): (count) => `Godkend ${count} anmodninger?`
// en (upstream, compiled): (count) => `Approve ${count} requests?`
// kl (upstream, compiled): (count) => `Godkend ${count} anmodninger?`
String _daApproveAllAsk(Object? a0) => todoMessage('cAdmin.approveAllAsk', [a0]);
String _enApproveAllAsk(Object? a0) => todoMessage('cAdmin.approveAllAsk', [a0]);
String _klApproveAllAsk(Object? a0) => todoMessage('cAdmin.approveAllAsk', [a0]);

// ---- cAdmin.approveAllYes ----
// da (upstream, compiled): (count) => `Godkend ${count}`
// en (upstream, compiled): (count) => `Approve ${count}`
// kl (upstream, compiled): (count) => `Godkend ${count}`
String _daApproveAllYes(Object? a0) => todoMessage('cAdmin.approveAllYes', [a0]);
String _enApproveAllYes(Object? a0) => todoMessage('cAdmin.approveAllYes', [a0]);
String _klApproveAllYes(Object? a0) => todoMessage('cAdmin.approveAllYes', [a0]);

// ---- cAdmin.approvedAll ----
// da (upstream, compiled): (count) => count === 1 ? "1 anmodning er godkendt" : `${count} anmodninger er godkendt`
// en (upstream, compiled): (count) => count === 1 ? "1 request was approved" : `${count} requests were approved`
// kl (upstream, compiled): (count) => count === 1 ? "1 anmodning er godkendt" : `${count} anmodninger er godkendt`
String _daApprovedAll(Object? a0) => todoMessage('cAdmin.approvedAll', [a0]);
String _enApprovedAll(Object? a0) => todoMessage('cAdmin.approvedAll', [a0]);
String _klApprovedAll(Object? a0) => todoMessage('cAdmin.approvedAll', [a0]);

// ---- cAdmin.approveAllFailed ----
// da (upstream, compiled): (count) => count === 1 ? "1 anmodning kunne ikke godkendes. Pr\xF8v igen." : `${count} anmodninger kunne ikke godkendes. Pr\xF8v igen.`
// en (upstream, compiled): (count) => count === 1 ? "1 request couldn't be approved. Please try again." : `${count} requests couldn't be approved. Please try again.`
// kl (upstream, compiled): (count) => count === 1 ? "1 anmodning kunne ikke godkendes. Pr\xF8v igen." : `${count} anmodninger kunne ikke godkendes. Pr\xF8v igen.`
String _daApproveAllFailed(Object? a0) => todoMessage('cAdmin.approveAllFailed', [a0]);
String _enApproveAllFailed(Object? a0) => todoMessage('cAdmin.approveAllFailed', [a0]);
String _klApproveAllFailed(Object? a0) => todoMessage('cAdmin.approveAllFailed', [a0]);
