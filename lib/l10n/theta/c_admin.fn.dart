// HAND-WRITTEN Dart ports of the function messages in cAdmin.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_admin.dart';

typedef CAdminRequestedFn = RichMsg Function(RichSpan when);
typedef CAdminViaEventSignupFn = RichMsg Function(RichSpan event);
typedef CAdminRequestsHeadingFn = String Function(num count);
typedef CAdminApproveNameFn = String Function(String name);
typedef CAdminRejectNameFn = String Function(String name);
typedef CAdminBanNameFn = String Function(String name);
typedef CAdminApprovedNameFn = String Function(String name);
typedef CAdminRejectedNameFn = String Function(String name);
typedef CAdminBannedNameFn = String Function(String name);
typedef CAdminApproveAllAskFn = String Function(num count);
typedef CAdminApproveAllYesFn = String Function(num count);
typedef CAdminApprovedAllFn = String Function(num count);
typedef CAdminApproveAllFailedFn = String Function(num count);

// ---- cAdmin.requested ----
RichMsg _daRequested(RichSpan when) =>
    RichMsg([const RichSpan.text('Anmodet '), when]);
RichMsg _enRequested(RichSpan when) =>
    RichMsg([const RichSpan.text('Requested '), when]);
RichMsg _klRequested(RichSpan when) =>
    RichMsg([when, const RichSpan.text(' qinnuigaa')]);

// ---- cAdmin.viaEventSignup ----
RichMsg _daViaEventSignup(RichSpan event) =>
    RichMsg([const RichSpan.text('via tilmelding til '), event]);
RichMsg _enViaEventSignup(RichSpan event) =>
    RichMsg([const RichSpan.text('by signing up for '), event]);
RichMsg _klViaEventSignup(RichSpan event) =>
    RichMsg([const RichSpan.text('nalunaarneq aqqutigalugu: '), event]);

// ---- cAdmin.requestsHeading ----
String _daRequestsHeading(num count) => 'Anmodninger om medlemskab ($count)';
String _enRequestsHeading(num count) => 'Membership requests ($count)';
String _klRequestsHeading(num count) =>
    'Ilaasortanngornissamut qinnuteqaatit ($count)';

// ---- cAdmin.approveName ----
String _daApproveName(String name) => 'Godkend $name';
String _enApproveName(String name) => 'Approve $name';
String _klApproveName(String name) => '$name akueriuk';

// ---- cAdmin.rejectName ----
String _daRejectName(String name) => 'Afvis $name';
String _enRejectName(String name) => 'Decline $name';
String _klRejectName(String name) => '$name itigartiguk';

// ---- cAdmin.banName ----
String _daBanName(String name) => 'Udeluk $name';
String _enBanName(String name) => 'Ban $name';
String _klBanName(String name) => '$name mattuguk';

// ---- cAdmin.approvedName ----
String _daApprovedName(String name) => '$name er godkendt';
String _enApprovedName(String name) => '$name was approved';
String _klApprovedName(String name) => '$name akuerineqarpoq';

// ---- cAdmin.rejectedName ----
String _daRejectedName(String name) => '$name er afvist';
String _enRejectedName(String name) => '$name was declined';
String _klRejectedName(String name) => '$name itigartinneqarpoq';

// ---- cAdmin.bannedName ----
String _daBannedName(String name) => '$name er udelukket';
String _enBannedName(String name) => '$name was banned';
String _klBannedName(String name) => '$name mattunneqarpoq';

// ---- cAdmin.approveAllAsk ----
String _daApproveAllAsk(num count) => 'Godkend $count anmodninger?';
String _enApproveAllAsk(num count) => 'Approve $count requests?';
String _klApproveAllAsk(num count) => 'Qinnuteqaatit $count akuerissavigit?';

// ---- cAdmin.approveAllYes ----
String _daApproveAllYes(num count) => 'Godkend $count';
String _enApproveAllYes(num count) => 'Approve $count';
String _klApproveAllYes(num count) => '$count akueriuk';

// ---- cAdmin.approvedAll ----
String _daApprovedAll(num count) =>
    count == 1 ? '1 anmodning er godkendt' : '$count anmodninger er godkendt';
String _enApprovedAll(num count) =>
    count == 1 ? '1 request was approved' : '$count requests were approved';
String _klApprovedAll(num count) => 'Qinnuteqaatit $count akuerineqarput';

// ---- cAdmin.approveAllFailed ----
String _daApproveAllFailed(num count) => count == 1
    ? '1 anmodning kunne ikke godkendes. Prøv igen.'
    : '$count anmodninger kunne ikke godkendes. Prøv igen.';
String _enApproveAllFailed(num count) => count == 1
    ? "1 request couldn't be approved. Please try again."
    : "$count requests couldn't be approved. Please try again.";
String _klApproveAllFailed(num count) =>
    'Qinnuteqaatit $count akuerineqarsinnaanngillat. Misileeqqigit.';
