// HAND-WRITTEN Dart ports of the function messages in groupCreate.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_create.dart';

typedef GroupCreateSubGroupOfFn = String Function(Object? a0);
typedef GroupCreateRuleTitleFn = String Function(Object? a0);
typedef GroupCreateRuleBodyFn = String Function(Object? a0);
typedef GroupCreateRemoveRuleFn = String Function(Object? a0);
typedef GroupCreateQuestionFn = String Function(Object? a0);
typedef GroupCreateRemoveQuestionFn = String Function(Object? a0);
typedef GroupCreateWizardStepOfFn = String Function(Object? a0, Object? a1);
typedef GroupCreateWizardChangeLabelFn = String Function(Object? a0);
typedef GroupCreateRemoveSubGroupFn = String Function(Object? a0);
typedef GroupCreateSubGroupPlaceholderFn = String Function(Object? a0);
typedef GroupCreateRulesSummaryFn = String Function(Object? a0, Object? a1);
typedef GroupCreateTabsSummaryFn = String Function(Object? a0, Object? a1, Object? a2);
typedef GroupCreatePostsSummaryFn = String Function(Object? a0, Object? a1);
typedef GroupCreateProposalOneSubGroupFn = String Function(Object? a0);
typedef GroupCreateProposalSubGroupsFn = String Function(Object? a0);
typedef GroupCreateInviteCreatedFn = String Function(Object? a0);

// ---- groupCreate.subGroupOf ----
// da (upstream, compiled): (parent) => `Undergruppe af ${parent}`
// en (upstream, compiled): (parent) => `Subgroup of ${parent}`
// kl (upstream, compiled): (parent) => `${parent}: eqimattat ataaniittut`
String _daSubGroupOf(Object? a0) => todoMessage('groupCreate.subGroupOf', [a0]);
String _enSubGroupOf(Object? a0) => todoMessage('groupCreate.subGroupOf', [a0]);
String _klSubGroupOf(Object? a0) => todoMessage('groupCreate.subGroupOf', [a0]);

// ---- groupCreate.ruleTitle ----
// da (upstream, compiled): (n) => `Regel ${n}`
// en (upstream, compiled): (n) => `Rule ${n}`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n}`
String _daRuleTitle(Object? a0) => todoMessage('groupCreate.ruleTitle', [a0]);
String _enRuleTitle(Object? a0) => todoMessage('groupCreate.ruleTitle', [a0]);
String _klRuleTitle(Object? a0) => todoMessage('groupCreate.ruleTitle', [a0]);

// ---- groupCreate.ruleBody ----
// da (upstream, compiled): (n) => `Uddybning af regel ${n}`
// en (upstream, compiled): (n) => `More about rule ${n}`
// kl (upstream, compiled): (n) => `Uddybning af regel ${n}`
String _daRuleBody(Object? a0) => todoMessage('groupCreate.ruleBody', [a0]);
String _enRuleBody(Object? a0) => todoMessage('groupCreate.ruleBody', [a0]);
String _klRuleBody(Object? a0) => todoMessage('groupCreate.ruleBody', [a0]);

// ---- groupCreate.removeRule ----
// da (upstream, compiled): (n) => `Fjern regel ${n}`
// en (upstream, compiled): (n) => `Remove rule ${n}`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n} peeruk`
String _daRemoveRule(Object? a0) => todoMessage('groupCreate.removeRule', [a0]);
String _enRemoveRule(Object? a0) => todoMessage('groupCreate.removeRule', [a0]);
String _klRemoveRule(Object? a0) => todoMessage('groupCreate.removeRule', [a0]);

// ---- groupCreate.question ----
// da (upstream, compiled): (n) => `Sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n}`
String _daQuestion(Object? a0) => todoMessage('groupCreate.question', [a0]);
String _enQuestion(Object? a0) => todoMessage('groupCreate.question', [a0]);
String _klQuestion(Object? a0) => todoMessage('groupCreate.question', [a0]);

// ---- groupCreate.removeQuestion ----
// da (upstream, compiled): (n) => `Fjern sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Remove question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n} peeruk`
String _daRemoveQuestion(Object? a0) => todoMessage('groupCreate.removeQuestion', [a0]);
String _enRemoveQuestion(Object? a0) => todoMessage('groupCreate.removeQuestion', [a0]);
String _klRemoveQuestion(Object? a0) => todoMessage('groupCreate.removeQuestion', [a0]);

// ---- groupCreate.wizardStepOf ----
// da (upstream, compiled): (n, total) => `Trin ${n} af ${total}`
// en (upstream, compiled): (n, total) => `Step ${n} of ${total}`
// kl (upstream, compiled): (n, total) => `Trin ${n} af ${total}`
String _daWizardStepOf(Object? a0, Object? a1) => todoMessage('groupCreate.wizardStepOf', [a0, a1]);
String _enWizardStepOf(Object? a0, Object? a1) => todoMessage('groupCreate.wizardStepOf', [a0, a1]);
String _klWizardStepOf(Object? a0, Object? a1) => todoMessage('groupCreate.wizardStepOf', [a0, a1]);

// ---- groupCreate.wizardChangeLabel ----
// da (upstream, compiled): (label) => `\xC6ndr ${label.toLocaleLowerCase("da")}`
// en (upstream, compiled): (label) => `Change ${label.toLowerCase()}`
// kl (upstream, compiled): (label) => `\xC6ndr ${label.toLocaleLowerCase("da")}`
String _daWizardChangeLabel(Object? a0) => todoMessage('groupCreate.wizardChangeLabel', [a0]);
String _enWizardChangeLabel(Object? a0) => todoMessage('groupCreate.wizardChangeLabel', [a0]);
String _klWizardChangeLabel(Object? a0) => todoMessage('groupCreate.wizardChangeLabel', [a0]);

// ---- groupCreate.removeSubGroup ----
// da (upstream, compiled): (n) => `Fjern undergruppe ${n}`
// en (upstream, compiled): (n) => `Remove subgroup ${n}`
// kl (upstream, compiled): (n) => `Eqimattaq ataaniittoq ${n} peeruk`
String _daRemoveSubGroup(Object? a0) => todoMessage('groupCreate.removeSubGroup', [a0]);
String _enRemoveSubGroup(Object? a0) => todoMessage('groupCreate.removeSubGroup', [a0]);
String _klRemoveSubGroup(Object? a0) => todoMessage('groupCreate.removeSubGroup', [a0]);

// ---- groupCreate.subGroupPlaceholder ----
// da (upstream, compiled): (n) => `Navn p\xE5 undergruppe ${n}`
// en (upstream, compiled): (n) => `Name of subgroup ${n}`
// kl (upstream, compiled): (n) => `Navn p\xE5 undergruppe ${n}`
String _daSubGroupPlaceholder(Object? a0) => todoMessage('groupCreate.subGroupPlaceholder', [a0]);
String _enSubGroupPlaceholder(Object? a0) => todoMessage('groupCreate.subGroupPlaceholder', [a0]);
String _klSubGroupPlaceholder(Object? a0) => todoMessage('groupCreate.subGroupPlaceholder', [a0]);

// ---- groupCreate.rulesSummary ----
// da (upstream, compiled): (rules, questions) => (rules === 0 ? "Ingen regler" : rules === 1 ? "1 regel" : `${rules} regler`) + (questions === null ? "" : questions === 0 ? ", ingen sp\xF8rgsm\xE5l" : `, ${questions} sp\xF8rgsm\xE5l`)
// en (upstream, compiled): (rules, questions) => (rules === 0 ? "No rules" : rules === 1 ? "1 rule" : `${rules} rules`) + (questions === null ? "" : questions === 0 ? ", no questions" : questions === 1 ? ", 1 question" : `, ${questions} questions`)
// kl (upstream, compiled): (rules, questions) => (rules === 0 ? "Ingen regler" : rules === 1 ? "1 regel" : `${rules} regler`) + (questions === null ? "" : questions === 0 ? ", ingen sp\xF8rgsm\xE5l" : `, ${questions} sp\xF8rgsm\xE5l`)
String _daRulesSummary(Object? a0, Object? a1) => todoMessage('groupCreate.rulesSummary', [a0, a1]);
String _enRulesSummary(Object? a0, Object? a1) => todoMessage('groupCreate.rulesSummary', [a0, a1]);
String _klRulesSummary(Object? a0, Object? a1) => todoMessage('groupCreate.rulesSummary', [a0, a1]);

// ---- groupCreate.tabsSummary ----
// da (upstream, compiled): (documents, hidden, emojis) => (documents === null ? "" : documents === "moderators_only" ? "Kun gruppeadministrator og ordstyrere l\xE6gger dokumenter op. " : "Alle l\xE6gger dokumenter op. ") + (emojis === null ? "" : emojis === "members" ? "Alle tilf\xF8jer emojis. " : "Kun gruppeadministrator tilf\xF8jer emojis. ") + (hidden.length > 0 ? `Skjuler ${list(hidden, "og")}.` : "Alle faner vises.")
// en (upstream, compiled): (documents, hidden, emojis) => (documents === null ? "" : documents === "moderators_only" ? "Only the group admin and moderators upload documents. " : "Everyone uploads documents. ") + (emojis === null ? "" : emojis === "members" ? "Everyone adds emojis. " : "Only the group admin adds emojis. ") + (hidden.length > 0 ? `Hides ${list(hidden, "and")}.` : "All tabs are shown.")
// kl (upstream, compiled): (documents, hidden, emojis) => (documents === null ? "" : documents === "moderators_only" ? "Kun gruppeadministrator og ordstyrere l\xE6gger dokumenter op. " : "Alle l\xE6gger dokumenter op. ") + (emojis === null ? "" : emojis === "members" ? "Alle tilf\xF8jer emojis. " : "Kun gruppeadministrator tilf\xF8jer emojis. ") + (hidden.length > 0 ? `Skjuler ${list(hidden, "og")}.` : "Alle faner vises.")
String _daTabsSummary(Object? a0, Object? a1, Object? a2) => todoMessage('groupCreate.tabsSummary', [a0, a1, a2]);
String _enTabsSummary(Object? a0, Object? a1, Object? a2) => todoMessage('groupCreate.tabsSummary', [a0, a1, a2]);
String _klTabsSummary(Object? a0, Object? a1, Object? a2) => todoMessage('groupCreate.tabsSummary', [a0, a1, a2]);

// ---- groupCreate.postsSummary ----
// da (upstream, compiled): (anonymous, publicPosts) => (anonymous ? "Anonyme opslag tilladt" : "Ingen anonyme opslag") + (publicPosts === null ? "" : publicPosts ? ", offentlige opslag tilladt" : ", ingen offentlige opslag")
// en (upstream, compiled): (anonymous, publicPosts) => (anonymous ? "Anonymous posts allowed" : "No anonymous posts") + (publicPosts === null ? "" : publicPosts ? ", public posts allowed" : ", no public posts")
// kl (upstream, compiled): (anonymous, publicPosts) => (anonymous ? "Anonyme opslag tilladt" : "Ingen anonyme opslag") + (publicPosts === null ? "" : publicPosts ? ", offentlige opslag tilladt" : ", ingen offentlige opslag")
String _daPostsSummary(Object? a0, Object? a1) => todoMessage('groupCreate.postsSummary', [a0, a1]);
String _enPostsSummary(Object? a0, Object? a1) => todoMessage('groupCreate.postsSummary', [a0, a1]);
String _klPostsSummary(Object? a0, Object? a1) => todoMessage('groupCreate.postsSummary', [a0, a1]);

// ---- groupCreate.proposalOneSubGroup ----
// da (upstream, compiled): (name) => `Undergruppen ${name}`
// en (upstream, compiled): (name) => `The subgroup ${name}`
// kl (upstream, compiled): (name) => `Undergruppen ${name}`
String _daProposalOneSubGroup(Object? a0) => todoMessage('groupCreate.proposalOneSubGroup', [a0]);
String _enProposalOneSubGroup(Object? a0) => todoMessage('groupCreate.proposalOneSubGroup', [a0]);
String _klProposalOneSubGroup(Object? a0) => todoMessage('groupCreate.proposalOneSubGroup', [a0]);

// ---- groupCreate.proposalSubGroups ----
// da (upstream, compiled): (names) => `Undergrupperne ${list(names, "og")}`
// en (upstream, compiled): (names) => `The subgroups ${list(names, "and")}`
// kl (upstream, compiled): (names) => `Undergrupperne ${list(names, "og")}`
String _daProposalSubGroups(Object? a0) => todoMessage('groupCreate.proposalSubGroups', [a0]);
String _enProposalSubGroups(Object? a0) => todoMessage('groupCreate.proposalSubGroups', [a0]);
String _klProposalSubGroups(Object? a0) => todoMessage('groupCreate.proposalSubGroups', [a0]);

// ---- groupCreate.inviteCreated ----
// da (upstream, compiled): (name) => `${name} er oprettet`
// en (upstream, compiled): (name) => `${name} has been created`
// kl (upstream, compiled): (name) => `${name} er oprettet`
String _daInviteCreated(Object? a0) => todoMessage('groupCreate.inviteCreated', [a0]);
String _enInviteCreated(Object? a0) => todoMessage('groupCreate.inviteCreated', [a0]);
String _klInviteCreated(Object? a0) => todoMessage('groupCreate.inviteCreated', [a0]);
