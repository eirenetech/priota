// HAND-WRITTEN Dart ports of the function messages in groupsAdmin.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groups_admin.dart';

typedef GroupsAdminRequestsTitleFn = String Function(String group);
typedef GroupsAdminSubGroupsTitleFn = String Function(String group);
typedef GroupsAdminSpamTitleFn = String Function(String group);
typedef GroupsAdminTabsTitleFn = String Function(String group);
typedef GroupsAdminGroupChatTitleFn = String Function(String group);
typedef GroupsAdminGroupChatDeleteFullFn = String Function(num messages);
typedef GroupsAdminGroupChatDeleteTypeNameFn = String Function(String group);
typedef GroupsAdminModerationTitleFn = String Function(String group);
typedef GroupsAdminSwitchToTitleFn = String Function(String label);
typedef GroupsAdminStatsTitleFn = String Function(String group);
typedef GroupsAdminStatsParentIntroFn = String Function(
  String group,
  String count,
  String subGroupWord,
);
typedef GroupsAdminStatsIntroFn = String Function(String group);
typedef GroupsAdminSettingsTitleFn = String Function(String group);
typedef GroupsAdminDeleteGroupWarningFn = RichMsg Function(String group);
typedef GroupsAdminQuestionPlaceholderFn = String Function(num n);
typedef GroupsAdminRemoveQuestionFn = String Function(num n);

// ---- groupsAdmin.requestsTitle ----
// da (upstream, compiled): (group) => `Anmodninger \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Requests \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Anmodninger \xB7 Administration \xB7 ${group}`
String _daRequestsTitle(String group) =>
    'Anmodninger · Administration · $group';
String _enRequestsTitle(String group) => 'Requests · Administration · $group';
String _klRequestsTitle(String group) => 'Qinnuteqaatit · Aqutsineq · $group';

// ---- groupsAdmin.subGroupsTitle ----
// da (upstream, compiled): (group) => `Undergrupper \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Subgroups \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Undergrupper \xB7 Administration \xB7 ${group}`
String _daSubGroupsTitle(String group) =>
    'Undergrupper · Administration · $group';
String _enSubGroupsTitle(String group) => 'Subgroups · Administration · $group';
String _klSubGroupsTitle(String group) =>
    'Eqimattat ataaniittut · Aqutsineq · $group';

// ---- groupsAdmin.spamTitle ----
// da (upstream, compiled): (group) => `Spam-anmeldelser \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Spam reports \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Spam-anmeldelser \xB7 Administration \xB7 ${group}`
String _daSpamTitle(String group) =>
    'Spam-anmeldelser · Administration · $group';
String _enSpamTitle(String group) => 'Spam reports · Administration · $group';
String _klSpamTitle(String group) =>
    'Spam-imik nalunaarutiginninnerit · Aqutsineq · $group';

// ---- groupsAdmin.tabsTitle ----
// da (upstream, compiled): (group) => `Faner \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Tabs \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Faner \xB7 Administration \xB7 ${group}`
String _daTabsTitle(String group) => 'Faner · Administration · $group';
String _enTabsTitle(String group) => 'Tabs · Administration · $group';
String _klTabsTitle(String group) => 'Fanet · Aqutsineq · $group';

// ---- groupsAdmin.groupChatTitle ----
// da (upstream, compiled): (group) => `Gruppechat \xB7 ${group}`
// en (upstream, compiled): (group) => `Group chat \xB7 ${group}`
// kl (upstream, compiled): (group) => `Gruppechat \xB7 ${group}`
String _daGroupChatTitle(String group) => 'Gruppechat · $group';
String _enGroupChatTitle(String group) => 'Group chat · $group';
String _klGroupChatTitle(String group) =>
    'Eqimattami oqaloqatigiinneq · $group';

// ---- groupsAdmin.groupChatDeleteFull ----
// da (upstream, compiled): (messages) => `Gruppechatten har ${messages.toLocaleString(INTL_TAG.da)} ${messages === 1 ? "besked" : "beskeder"}. ${messages === 1 ? "Den bliver" : "De bliver alle"} slettet for alle gruppens medlemmer og kan ikke hentes tilbage.`
// en (upstream, compiled): (messages) => `The group chat has ${messages.toLocaleString(INTL_TAG.en)} ${messages === 1 ? "message" : "messages"}. ${messages === 1 ? "It is" : "They are all"} deleted for every member of the group and can't be brought back.`
// kl (upstream, compiled): (messages) => `Gruppechatten har ${messages.toLocaleString(INTL_TAG.da)} ${messages === 1 ? "besked" : "beskeder"}. ${messages === 1 ? "Den bliver" : "De bliver alle"} slettet for alle gruppens medlemmer og kan ikke hentes tilbage.`
String _daGroupChatDeleteFull(num messages) =>
    'Gruppechatten har ${_number('da', messages)} ${messages == 1 ? 'besked' : 'beskeder'}. '
    '${messages == 1 ? 'Den bliver' : 'De bliver alle'} slettet for alle gruppens medlemmer og kan ikke hentes tilbage.';
String _enGroupChatDeleteFull(num messages) =>
    'The group chat has ${_number('en_GB', messages)} ${messages == 1 ? 'message' : 'messages'}. '
    "${messages == 1 ? 'It is' : 'They are all'} deleted for every member of the group and can't be brought back.";
String _klGroupChatDeleteFull(num messages) =>
    'Eqimattami oqaloqatigiinnermi allakkat ${_number('da', messages)} peqarput. '
    'Eqimattami ilaasortanit tamanit peerneqassapput, utertinneqarsinnaanngillallu.';

// ---- groupsAdmin.groupChatDeleteTypeName ----
// da (upstream, compiled): (group) => `Skriv gruppens navn, ${group}, for at slette`
// en (upstream, compiled): (group) => `Type the group's name, ${group}, to delete`
// kl (upstream, compiled): (group) => `Skriv gruppens navn, ${group}, for at slette`
String _daGroupChatDeleteTypeName(String group) =>
    'Skriv gruppens navn, $group, for at slette';
String _enGroupChatDeleteTypeName(String group) =>
    "Type the group's name, $group, to delete";
String _klGroupChatDeleteTypeName(String group) =>
    'Peerniarlugu eqimattap aqqa, $group, allassavat';

// ---- groupsAdmin.moderationTitle ----
// da (upstream, compiled): (group) => `Moderering \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Moderation \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Moderering \xB7 Administration \xB7 ${group}`
String _daModerationTitle(String group) =>
    'Moderering · Administration · $group';
String _enModerationTitle(String group) =>
    'Moderation · Administration · $group';
String _klModerationTitle(String group) =>
    'Nakkutilliineq · Aqutsineq · $group';

// ---- groupsAdmin.switchToTitle ----
// da (upstream, compiled): (label) => `Skift til ${label}?`
// en (upstream, compiled): (label) => `Switch to ${label}?`
// kl (upstream, compiled): (label) => `${klCase(label, "-mut", "-imut")} allanngortinniarpiuk?`
String _daSwitchToTitle(String label) => 'Skift til $label?';
String _enSwitchToTitle(String label) => 'Switch to $label?';
String _klSwitchToTitle(String label) =>
    '${klCase(label, '-mut', '-imut')} allanngortinniarpiuk?';

// ---- groupsAdmin.statsTitle ----
// da (upstream, compiled): (group) => `Statistik \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Statistics \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Statistik \xB7 Administration \xB7 ${group}`
String _daStatsTitle(String group) => 'Statistik · Administration · $group';
String _enStatsTitle(String group) => 'Statistics · Administration · $group';
String _klStatsTitle(String group) => 'Kisitsisinngortat · Aqutsineq · $group';

// ---- groupsAdmin.statsParentIntro ----
// da (upstream, compiled): (group, count, subGroupWord) => `Samlet for ${group} og ${count} ${subGroupWord}.`
// en (upstream, compiled): (group, count, subGroupWord) => `Combined for ${group} and ${count} ${subGroupWord}.`
// kl (upstream, compiled): (group, count, subGroupWord) => `${group} aamma ${subGroupWord} ${count} katillutik.`
String _daStatsParentIntro(String group, String count, String subGroupWord) =>
    'Samlet for $group og $count $subGroupWord.';
String _enStatsParentIntro(String group, String count, String subGroupWord) =>
    'Combined for $group and $count $subGroupWord.';
String _klStatsParentIntro(String group, String count, String subGroupWord) =>
    '$group aamma $subGroupWord $count katillutik.';

// ---- groupsAdmin.statsIntro ----
// da (upstream, compiled): (group) => `Aktivitet og medlemstal for ${group}.`
// en (upstream, compiled): (group) => `Activity and membership for ${group}.`
// kl (upstream, compiled): (group) => `${group}: sammisat ilaasortallu amerlassusaat.`
String _daStatsIntro(String group) => 'Aktivitet og medlemstal for $group.';
String _enStatsIntro(String group) => 'Activity and membership for $group.';
String _klStatsIntro(String group) =>
    '$group: sammisat ilaasortallu amerlassusaat.';

// ---- groupsAdmin.settingsTitle ----
// da (upstream, compiled): (group) => `Gruppeindstillinger \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Group settings \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Gruppeindstillinger \xB7 Administration \xB7 ${group}`
String _daSettingsTitle(String group) =>
    'Gruppeindstillinger · Administration · $group';
String _enSettingsTitle(String group) =>
    'Group settings · Administration · $group';
String _klSettingsTitle(String group) =>
    'Eqimattamut inissiiffiit · Aqutsineq · $group';

// ---- groupsAdmin.deleteGroupWarning ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Dette sletter ", /* @__PURE__ */ (0, import_jsx_runtime.jsx)("span", { className: "font-semibold text-foreground", children: group }), " permanent \u2014 alle opslag, begivenheder, medlemskaber og indhold forsvinder. Handlingen kan ikke fortrydes." ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "This permanently deletes ", /* @__PURE__ */ (0, import_jsx_runtime.jsx)("span", { className: "font-semibold text-foreground", children: group }), " \u2014 all posts, events, memberships and content will be gone. This can't be undone." ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ /* @__PURE__ */ (0, import_jsx_runtime.jsx)("span", { className: "font-semibold text-foreground", children: group }), " atajuartumik peerneqassapput \u2014 allagarsiussat, pisussat, ilaasortaanerit imarisallu tamarmik tammassapput. Utertinneqarsinnaanngilaq." ] })
RichMsg _daDeleteGroupWarning(String group) => RichMsg([
  const RichSpan.text('Dette sletter '),
  RichSpan.bold(group),
  const RichSpan.text(
    ' permanent — alle opslag, begivenheder, medlemskaber og indhold forsvinder. Handlingen kan ikke fortrydes.',
  ),
]);
RichMsg _enDeleteGroupWarning(String group) => RichMsg([
  const RichSpan.text('This permanently deletes '),
  RichSpan.bold(group),
  const RichSpan.text(
    " — all posts, events, memberships and content will be gone. This can't be undone.",
  ),
]);
RichMsg _klDeleteGroupWarning(String group) => RichMsg([
  RichSpan.bold(group),
  const RichSpan.text(
    ' atajuartumik peerneqassapput — allagarsiussat, pisussat, ilaasortaanerit imarisallu tamarmik tammassapput. '
    'Utertinneqarsinnaanngilaq.',
  ),
]);

// ---- groupsAdmin.questionPlaceholder ----
// da (upstream, compiled): (n) => `Sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n}`
String _daQuestionPlaceholder(num n) => 'Spørgsmål $n';
String _enQuestionPlaceholder(num n) => 'Question $n';
String _klQuestionPlaceholder(num n) => 'Apeqqut $n';

// ---- groupsAdmin.removeQuestion ----
// da (upstream, compiled): (n) => `Fjern sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Remove question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n} peeruk`
String _daRemoveQuestion(num n) => 'Fjern spørgsmål $n';
String _enRemoveQuestion(num n) => 'Remove question $n';
String _klRemoveQuestion(num n) => 'Apeqqut $n peeruk';

/// `n.toLocaleString(INTL_TAG[locale])`: "1.234" in Danish, "1,234" in English.
String _number(String tag, num n) => NumberFormat.decimalPattern(tag).format(n);
