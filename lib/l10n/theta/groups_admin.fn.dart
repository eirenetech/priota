// HAND-WRITTEN Dart ports of the function messages in groupsAdmin.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groups_admin.dart';

typedef GroupsAdminRequestsTitleFn = String Function(Object? a0);
typedef GroupsAdminSubGroupsTitleFn = String Function(Object? a0);
typedef GroupsAdminSpamTitleFn = String Function(Object? a0);
typedef GroupsAdminTabsTitleFn = String Function(Object? a0);
typedef GroupsAdminGroupChatTitleFn = String Function(Object? a0);
typedef GroupsAdminGroupChatDeleteFullFn = String Function(Object? a0);
typedef GroupsAdminGroupChatDeleteTypeNameFn = String Function(Object? a0);
typedef GroupsAdminModerationTitleFn = String Function(Object? a0);
typedef GroupsAdminSwitchToTitleFn = String Function(Object? a0);
typedef GroupsAdminStatsTitleFn = String Function(Object? a0);
typedef GroupsAdminStatsParentIntroFn = String Function(Object? a0, Object? a1, Object? a2);
typedef GroupsAdminStatsIntroFn = String Function(Object? a0);
typedef GroupsAdminSettingsTitleFn = String Function(Object? a0);
typedef GroupsAdminDeleteGroupWarningFn = String Function(Object? a0);
typedef GroupsAdminQuestionPlaceholderFn = String Function(Object? a0);
typedef GroupsAdminRemoveQuestionFn = String Function(Object? a0);

// ---- groupsAdmin.requestsTitle ----
// da (upstream, compiled): (group) => `Anmodninger \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Requests \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Anmodninger \xB7 Administration \xB7 ${group}`
String _daRequestsTitle(Object? a0) => todoMessage('groupsAdmin.requestsTitle', [a0]);
String _enRequestsTitle(Object? a0) => todoMessage('groupsAdmin.requestsTitle', [a0]);
String _klRequestsTitle(Object? a0) => todoMessage('groupsAdmin.requestsTitle', [a0]);

// ---- groupsAdmin.subGroupsTitle ----
// da (upstream, compiled): (group) => `Undergrupper \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Subgroups \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Undergrupper \xB7 Administration \xB7 ${group}`
String _daSubGroupsTitle(Object? a0) => todoMessage('groupsAdmin.subGroupsTitle', [a0]);
String _enSubGroupsTitle(Object? a0) => todoMessage('groupsAdmin.subGroupsTitle', [a0]);
String _klSubGroupsTitle(Object? a0) => todoMessage('groupsAdmin.subGroupsTitle', [a0]);

// ---- groupsAdmin.spamTitle ----
// da (upstream, compiled): (group) => `Spam-anmeldelser \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Spam reports \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Spam-anmeldelser \xB7 Administration \xB7 ${group}`
String _daSpamTitle(Object? a0) => todoMessage('groupsAdmin.spamTitle', [a0]);
String _enSpamTitle(Object? a0) => todoMessage('groupsAdmin.spamTitle', [a0]);
String _klSpamTitle(Object? a0) => todoMessage('groupsAdmin.spamTitle', [a0]);

// ---- groupsAdmin.tabsTitle ----
// da (upstream, compiled): (group) => `Faner \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Tabs \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Faner \xB7 Administration \xB7 ${group}`
String _daTabsTitle(Object? a0) => todoMessage('groupsAdmin.tabsTitle', [a0]);
String _enTabsTitle(Object? a0) => todoMessage('groupsAdmin.tabsTitle', [a0]);
String _klTabsTitle(Object? a0) => todoMessage('groupsAdmin.tabsTitle', [a0]);

// ---- groupsAdmin.groupChatTitle ----
// da (upstream, compiled): (group) => `Gruppechat \xB7 ${group}`
// en (upstream, compiled): (group) => `Group chat \xB7 ${group}`
// kl (upstream, compiled): (group) => `Gruppechat \xB7 ${group}`
String _daGroupChatTitle(Object? a0) => todoMessage('groupsAdmin.groupChatTitle', [a0]);
String _enGroupChatTitle(Object? a0) => todoMessage('groupsAdmin.groupChatTitle', [a0]);
String _klGroupChatTitle(Object? a0) => todoMessage('groupsAdmin.groupChatTitle', [a0]);

// ---- groupsAdmin.groupChatDeleteFull ----
// da (upstream, compiled): (messages) => `Gruppechatten har ${messages.toLocaleString(INTL_TAG.da)} ${messages === 1 ? "besked" : "beskeder"}. ${messages === 1 ? "Den bliver" : "De bliver alle"} slettet for alle gruppens medlemmer og kan ikke hentes tilbage.`
// en (upstream, compiled): (messages) => `The group chat has ${messages.toLocaleString(INTL_TAG.en)} ${messages === 1 ? "message" : "messages"}. ${messages === 1 ? "It is" : "They are all"} deleted for every member of the group and can't be brought back.`
// kl (upstream, compiled): (messages) => `Gruppechatten har ${messages.toLocaleString(INTL_TAG.da)} ${messages === 1 ? "besked" : "beskeder"}. ${messages === 1 ? "Den bliver" : "De bliver alle"} slettet for alle gruppens medlemmer og kan ikke hentes tilbage.`
String _daGroupChatDeleteFull(Object? a0) => todoMessage('groupsAdmin.groupChatDeleteFull', [a0]);
String _enGroupChatDeleteFull(Object? a0) => todoMessage('groupsAdmin.groupChatDeleteFull', [a0]);
String _klGroupChatDeleteFull(Object? a0) => todoMessage('groupsAdmin.groupChatDeleteFull', [a0]);

// ---- groupsAdmin.groupChatDeleteTypeName ----
// da (upstream, compiled): (group) => `Skriv gruppens navn, ${group}, for at slette`
// en (upstream, compiled): (group) => `Type the group's name, ${group}, to delete`
// kl (upstream, compiled): (group) => `Skriv gruppens navn, ${group}, for at slette`
String _daGroupChatDeleteTypeName(Object? a0) => todoMessage('groupsAdmin.groupChatDeleteTypeName', [a0]);
String _enGroupChatDeleteTypeName(Object? a0) => todoMessage('groupsAdmin.groupChatDeleteTypeName', [a0]);
String _klGroupChatDeleteTypeName(Object? a0) => todoMessage('groupsAdmin.groupChatDeleteTypeName', [a0]);

// ---- groupsAdmin.moderationTitle ----
// da (upstream, compiled): (group) => `Moderering \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Moderation \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Moderering \xB7 Administration \xB7 ${group}`
String _daModerationTitle(Object? a0) => todoMessage('groupsAdmin.moderationTitle', [a0]);
String _enModerationTitle(Object? a0) => todoMessage('groupsAdmin.moderationTitle', [a0]);
String _klModerationTitle(Object? a0) => todoMessage('groupsAdmin.moderationTitle', [a0]);

// ---- groupsAdmin.switchToTitle ----
// da (upstream, compiled): (label) => `Skift til ${label}?`
// en (upstream, compiled): (label) => `Switch to ${label}?`
// kl (upstream, compiled): (label) => `${klCase(label, "-mut", "-imut")} allanngortinniarpiuk?`
String _daSwitchToTitle(Object? a0) => todoMessage('groupsAdmin.switchToTitle', [a0]);
String _enSwitchToTitle(Object? a0) => todoMessage('groupsAdmin.switchToTitle', [a0]);
String _klSwitchToTitle(Object? a0) => todoMessage('groupsAdmin.switchToTitle', [a0]);

// ---- groupsAdmin.statsTitle ----
// da (upstream, compiled): (group) => `Statistik \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Statistics \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Statistik \xB7 Administration \xB7 ${group}`
String _daStatsTitle(Object? a0) => todoMessage('groupsAdmin.statsTitle', [a0]);
String _enStatsTitle(Object? a0) => todoMessage('groupsAdmin.statsTitle', [a0]);
String _klStatsTitle(Object? a0) => todoMessage('groupsAdmin.statsTitle', [a0]);

// ---- groupsAdmin.statsParentIntro ----
// da (upstream, compiled): (group, count, subGroupWord) => `Samlet for ${group} og ${count} ${subGroupWord}.`
// en (upstream, compiled): (group, count, subGroupWord) => `Combined for ${group} and ${count} ${subGroupWord}.`
// kl (upstream, compiled): (group, count, subGroupWord) => `${group} aamma ${subGroupWord} ${count} katillutik.`
String _daStatsParentIntro(Object? a0, Object? a1, Object? a2) => todoMessage('groupsAdmin.statsParentIntro', [a0, a1, a2]);
String _enStatsParentIntro(Object? a0, Object? a1, Object? a2) => todoMessage('groupsAdmin.statsParentIntro', [a0, a1, a2]);
String _klStatsParentIntro(Object? a0, Object? a1, Object? a2) => todoMessage('groupsAdmin.statsParentIntro', [a0, a1, a2]);

// ---- groupsAdmin.statsIntro ----
// da (upstream, compiled): (group) => `Aktivitet og medlemstal for ${group}.`
// en (upstream, compiled): (group) => `Activity and membership for ${group}.`
// kl (upstream, compiled): (group) => `${group}: sammisat ilaasortallu amerlassusaat.`
String _daStatsIntro(Object? a0) => todoMessage('groupsAdmin.statsIntro', [a0]);
String _enStatsIntro(Object? a0) => todoMessage('groupsAdmin.statsIntro', [a0]);
String _klStatsIntro(Object? a0) => todoMessage('groupsAdmin.statsIntro', [a0]);

// ---- groupsAdmin.settingsTitle ----
// da (upstream, compiled): (group) => `Gruppeindstillinger \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Group settings \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Gruppeindstillinger \xB7 Administration \xB7 ${group}`
String _daSettingsTitle(Object? a0) => todoMessage('groupsAdmin.settingsTitle', [a0]);
String _enSettingsTitle(Object? a0) => todoMessage('groupsAdmin.settingsTitle', [a0]);
String _klSettingsTitle(Object? a0) => todoMessage('groupsAdmin.settingsTitle', [a0]);

// ---- groupsAdmin.deleteGroupWarning ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Dette sletter ", /* @__PURE__ */ (0, import_jsx_runtime.jsx)("span", { className: "font-semibold text-foreground", children: group }), " permanent \u2014 alle opslag, begivenheder, medlemskaber og indhold forsvinder. Handlingen kan ikke fortrydes." ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "This permanently deletes ", /* @__PURE__ */ (0, import_jsx_runtime.jsx)("span", { className: "font-semibold text-foreground", children: group }), " \u2014 all posts, events, memberships and content will be gone. This can't be undone." ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ /* @__PURE__ */ (0, import_jsx_runtime.jsx)("span", { className: "font-semibold text-foreground", children: group }), " atajuartumik peerneqassapput \u2014 allagarsiussat, pisussat, ilaasortaanerit imarisallu tamarmik tammassapput. Utertinneqarsinnaanngilaq." ] })
String _daDeleteGroupWarning(Object? a0) => todoMessage('groupsAdmin.deleteGroupWarning', [a0]);
String _enDeleteGroupWarning(Object? a0) => todoMessage('groupsAdmin.deleteGroupWarning', [a0]);
String _klDeleteGroupWarning(Object? a0) => todoMessage('groupsAdmin.deleteGroupWarning', [a0]);

// ---- groupsAdmin.questionPlaceholder ----
// da (upstream, compiled): (n) => `Sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n}`
String _daQuestionPlaceholder(Object? a0) => todoMessage('groupsAdmin.questionPlaceholder', [a0]);
String _enQuestionPlaceholder(Object? a0) => todoMessage('groupsAdmin.questionPlaceholder', [a0]);
String _klQuestionPlaceholder(Object? a0) => todoMessage('groupsAdmin.questionPlaceholder', [a0]);

// ---- groupsAdmin.removeQuestion ----
// da (upstream, compiled): (n) => `Fjern sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Remove question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n} peeruk`
String _daRemoveQuestion(Object? a0) => todoMessage('groupsAdmin.removeQuestion', [a0]);
String _enRemoveQuestion(Object? a0) => todoMessage('groupsAdmin.removeQuestion', [a0]);
String _klRemoveQuestion(Object? a0) => todoMessage('groupsAdmin.removeQuestion', [a0]);
