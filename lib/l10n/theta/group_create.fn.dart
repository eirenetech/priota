// HAND-WRITTEN Dart ports of the function messages in groupCreate.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_create.dart';

/// "A, B og C": the last two joined by the language's "and" (upstream `list`).
String _list(List<String> items, String and) => items.length < 2
    ? (items.isEmpty ? '' : items[0])
    : '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';

typedef GroupCreateSubGroupOfFn = String Function(String parent);
typedef GroupCreateRuleTitleFn = String Function(num n);
typedef GroupCreateRuleBodyFn = String Function(num n);
typedef GroupCreateRemoveRuleFn = String Function(num n);
typedef GroupCreateQuestionFn = String Function(num n);
typedef GroupCreateRemoveQuestionFn = String Function(num n);
typedef GroupCreateWizardStepOfFn = String Function(num n, num total);
typedef GroupCreateWizardChangeLabelFn = String Function(String label);
typedef GroupCreateRemoveSubGroupFn = String Function(num n);
typedef GroupCreateSubGroupPlaceholderFn = String Function(num n);
typedef GroupCreateRulesSummaryFn = String Function(num rules, num? questions);
typedef GroupCreateTabsSummaryFn = String Function(
  String? documents,
  List<String> hidden,
  String? emojis,
);
typedef GroupCreatePostsSummaryFn = String Function(
  bool anonymous,
  bool? publicPosts,
);
typedef GroupCreateProposalOneSubGroupFn = String Function(String name);
typedef GroupCreateProposalSubGroupsFn = String Function(List<String> names);
typedef GroupCreateInviteCreatedFn = String Function(String name);

// ---- groupCreate.subGroupOf ----
// da (upstream, compiled): (parent) => `Undergruppe af ${parent}`
// en (upstream, compiled): (parent) => `Subgroup of ${parent}`
// kl (upstream, compiled): (parent) => `${parent}: eqimattat ataaniittut`
String _daSubGroupOf(String parent) => 'Undergruppe af $parent';
String _enSubGroupOf(String parent) => 'Subgroup of $parent';
String _klSubGroupOf(String parent) => '$parent: eqimattat ataaniittut';

// ---- groupCreate.ruleTitle ----
// da (upstream, compiled): (n) => `Regel ${n}`
// en (upstream, compiled): (n) => `Rule ${n}`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n}`
String _daRuleTitle(num n) => 'Regel $n';
String _enRuleTitle(num n) => 'Rule $n';
String _klRuleTitle(num n) => 'Malittarisassaq $n';

// ---- groupCreate.ruleBody ----
// da (upstream, compiled): (n) => `Uddybning af regel ${n}`
// en (upstream, compiled): (n) => `More about rule ${n}`
// kl (upstream, compiled): (n) => `Uddybning af regel ${n}`
String _daRuleBody(num n) => 'Uddybning af regel $n';
String _enRuleBody(num n) => 'More about rule $n';
String _klRuleBody(num n) =>
    'Malittarisassap ${klNum(n, '-p', '-ip')} nassuiarnera';

// ---- groupCreate.removeRule ----
// da (upstream, compiled): (n) => `Fjern regel ${n}`
// en (upstream, compiled): (n) => `Remove rule ${n}`
// kl (upstream, compiled): (n) => `Malittarisassaq ${n} peeruk`
String _daRemoveRule(num n) => 'Fjern regel $n';
String _enRemoveRule(num n) => 'Remove rule $n';
String _klRemoveRule(num n) => 'Malittarisassaq $n peeruk';

// ---- groupCreate.question ----
// da (upstream, compiled): (n) => `Sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n}`
String _daQuestion(num n) => 'Spørgsmål $n';
String _enQuestion(num n) => 'Question $n';
String _klQuestion(num n) => 'Apeqqut $n';

// ---- groupCreate.removeQuestion ----
// da (upstream, compiled): (n) => `Fjern sp\xF8rgsm\xE5l ${n}`
// en (upstream, compiled): (n) => `Remove question ${n}`
// kl (upstream, compiled): (n) => `Apeqqut ${n} peeruk`
String _daRemoveQuestion(num n) => 'Fjern spørgsmål $n';
String _enRemoveQuestion(num n) => 'Remove question $n';
String _klRemoveQuestion(num n) => 'Apeqqut $n peeruk';

// ---- groupCreate.wizardStepOf ----
// da (upstream, compiled): (n, total) => `Trin ${n} af ${total}`
// en (upstream, compiled): (n, total) => `Step ${n} of ${total}`
// kl (upstream, compiled): (n, total) => `Trin ${n} af ${total}`
String _daWizardStepOf(num n, num total) => 'Trin $n af $total';
String _enWizardStepOf(num n, num total) => 'Step $n of $total';
String _klWizardStepOf(num n, num total) => 'Alloriarneq $n / $total';

// ---- groupCreate.wizardChangeLabel ----
// da (upstream, compiled): (label) => `\xC6ndr ${label.toLocaleLowerCase("da")}`
// en (upstream, compiled): (label) => `Change ${label.toLowerCase()}`
// kl (upstream, compiled): (label) => `\xC6ndr ${label.toLocaleLowerCase("da")}`
String _daWizardChangeLabel(String label) => 'Ændr ${label.toLowerCase()}';
String _enWizardChangeLabel(String label) => 'Change ${label.toLowerCase()}';
String _klWizardChangeLabel(String label) =>
    'Allanngortiguk: ${label.toLowerCase()}';

// ---- groupCreate.removeSubGroup ----
// da (upstream, compiled): (n) => `Fjern undergruppe ${n}`
// en (upstream, compiled): (n) => `Remove subgroup ${n}`
// kl (upstream, compiled): (n) => `Eqimattaq ataaniittoq ${n} peeruk`
String _daRemoveSubGroup(num n) => 'Fjern undergruppe $n';
String _enRemoveSubGroup(num n) => 'Remove subgroup $n';
String _klRemoveSubGroup(num n) => 'Eqimattaq ataaniittoq $n peeruk';

// ---- groupCreate.subGroupPlaceholder ----
// da (upstream, compiled): (n) => `Navn p\xE5 undergruppe ${n}`
// en (upstream, compiled): (n) => `Name of subgroup ${n}`
// kl (upstream, compiled): (n) => `Navn p\xE5 undergruppe ${n}`
String _daSubGroupPlaceholder(num n) => 'Navn på undergruppe $n';
String _enSubGroupPlaceholder(num n) => 'Name of subgroup $n';
String _klSubGroupPlaceholder(num n) => 'Eqimattap ataaniittup $n-ata aqqa';

// ---- groupCreate.rulesSummary ----
// da (upstream, compiled): (rules, questions) => (rules === 0 ? "Ingen regler" : rules === 1 ? "1 regel" : `${rules} regler`) + (questions === null ? "" : questions === 0 ? ", ingen sp\xF8rgsm\xE5l" : `, ${questions} sp\xF8rgsm\xE5l`)
// en (upstream, compiled): (rules, questions) => (rules === 0 ? "No rules" : rules === 1 ? "1 rule" : `${rules} rules`) + (questions === null ? "" : questions === 0 ? ", no questions" : questions === 1 ? ", 1 question" : `, ${questions} questions`)
// kl (upstream, compiled): (rules, questions) => (rules === 0 ? "Ingen regler" : rules === 1 ? "1 regel" : `${rules} regler`) + (questions === null ? "" : questions === 0 ? ", ingen sp\xF8rgsm\xE5l" : `, ${questions} sp\xF8rgsm\xE5l`)
String _daRulesSummary(num rules, num? questions) =>
    (rules == 0
        ? 'Ingen regler'
        : rules == 1
        ? '1 regel'
        : '$rules regler') +
    (questions == null
        ? ''
        : questions == 0
        ? ', ingen spørgsmål'
        : ', $questions spørgsmål');
String _enRulesSummary(num rules, num? questions) =>
    (rules == 0
        ? 'No rules'
        : rules == 1
        ? '1 rule'
        : '$rules rules') +
    (questions == null
        ? ''
        : questions == 0
        ? ', no questions'
        : questions == 1
        ? ', 1 question'
        : ', $questions questions');
String _klRulesSummary(num rules, num? questions) =>
    (rules == 0
        ? 'Malittarisassaqanngilaq'
        : rules == 1
        ? 'Malittarisassaq 1'
        : 'Malittarisassat $rules') +
    (questions == null
        ? ''
        : questions == 0
        ? ', apeqquteqanngilaq'
        : questions == 1
        ? ', apeqqut 1'
        : ', apeqqutit $questions');

// ---- groupCreate.tabsSummary ----
// da (upstream, compiled): (documents, hidden, emojis) => (documents === null ? "" : documents === "moderators_only" ? "Kun gruppeadministrator og ordstyrere l\xE6gger dokumenter op. " : "Alle l\xE6gger dokumenter op. ") + (emojis === null ? "" : emojis === "members" ? "Alle tilf\xF8jer emojis. " : "Kun gruppeadministrator tilf\xF8jer emojis. ") + (hidden.length > 0 ? `Skjuler ${list(hidden, "og")}.` : "Alle faner vises.")
// en (upstream, compiled): (documents, hidden, emojis) => (documents === null ? "" : documents === "moderators_only" ? "Only the group admin and moderators upload documents. " : "Everyone uploads documents. ") + (emojis === null ? "" : emojis === "members" ? "Everyone adds emojis. " : "Only the group admin adds emojis. ") + (hidden.length > 0 ? `Hides ${list(hidden, "and")}.` : "All tabs are shown.")
// kl (upstream, compiled): (documents, hidden, emojis) => (documents === null ? "" : documents === "moderators_only" ? "Kun gruppeadministrator og ordstyrere l\xE6gger dokumenter op. " : "Alle l\xE6gger dokumenter op. ") + (emojis === null ? "" : emojis === "members" ? "Alle tilf\xF8jer emojis. " : "Kun gruppeadministrator tilf\xF8jer emojis. ") + (hidden.length > 0 ? `Skjuler ${list(hidden, "og")}.` : "Alle faner vises.")
String _daTabsSummary(String? documents, List<String> hidden, String? emojis) =>
    (documents == null
        ? ''
        : documents == 'moderators_only'
        ? 'Kun gruppeadministrator og ordstyrere lægger dokumenter op. '
        : 'Alle lægger dokumenter op. ') +
    (emojis == null
        ? ''
        : emojis == 'members'
        ? 'Alle tilføjer emojis. '
        : 'Kun gruppeadministrator tilføjer emojis. ') +
    (hidden.isNotEmpty
        ? 'Skjuler ${_list(hidden, 'og')}.'
        : 'Alle faner vises.');
String _enTabsSummary(String? documents, List<String> hidden, String? emojis) =>
    (documents == null
        ? ''
        : documents == 'moderators_only'
        ? 'Only the group admin and moderators upload documents. '
        : 'Everyone uploads documents. ') +
    (emojis == null
        ? ''
        : emojis == 'members'
        ? 'Everyone adds emojis. '
        : 'Only the group admin adds emojis. ') +
    (hidden.isNotEmpty
        ? 'Hides ${_list(hidden, 'and')}.'
        : 'All tabs are shown.');
String _klTabsSummary(String? documents, List<String> hidden, String? emojis) =>
    (documents == null
        ? ''
        : documents == 'moderators_only'
        ? 'Eqimattap aqutsisua nakkutilliisullu kisimik allakkianik ilanngussisarput. '
        : 'Tamarmik allakkianik ilanngussisinnaapput. ') +
    (emojis == null
        ? ''
        : emojis == 'members'
        ? 'Tamarmik emojinik ilanngussisinnaapput. '
        : 'Eqimattap aqutsisua kisimi emojinik ilanngussisarpoq. ') +
    (hidden.isNotEmpty
        ? 'Isertorneqartut: ${_list(hidden, 'aamma')}.'
        : 'Fanet tamarmik takutinneqarput.');

// ---- groupCreate.postsSummary ----
// da (upstream, compiled): (anonymous, publicPosts) => (anonymous ? "Anonyme opslag tilladt" : "Ingen anonyme opslag") + (publicPosts === null ? "" : publicPosts ? ", offentlige opslag tilladt" : ", ingen offentlige opslag")
// en (upstream, compiled): (anonymous, publicPosts) => (anonymous ? "Anonymous posts allowed" : "No anonymous posts") + (publicPosts === null ? "" : publicPosts ? ", public posts allowed" : ", no public posts")
// kl (upstream, compiled): (anonymous, publicPosts) => (anonymous ? "Anonyme opslag tilladt" : "Ingen anonyme opslag") + (publicPosts === null ? "" : publicPosts ? ", offentlige opslag tilladt" : ", ingen offentlige opslag")
String _daPostsSummary(bool anonymous, bool? publicPosts) =>
    (anonymous ? 'Anonyme opslag tilladt' : 'Ingen anonyme opslag') +
    (publicPosts == null
        ? ''
        : publicPosts
        ? ', offentlige opslag tilladt'
        : ', ingen offentlige opslag');
String _enPostsSummary(bool anonymous, bool? publicPosts) =>
    (anonymous ? 'Anonymous posts allowed' : 'No anonymous posts') +
    (publicPosts == null
        ? ''
        : publicPosts
        ? ', public posts allowed'
        : ', no public posts');
String _klPostsSummary(bool anonymous, bool? publicPosts) =>
    (anonymous
        ? 'Allagarsiussat ateqanngitsut akuerineqarput'
        : 'Allagarsiussat ateqanngitsut akuerineqanngillat') +
    (publicPosts == null
        ? ''
        : publicPosts
        ? ', allagarsiussat tamanut ammasut akuerineqarput'
        : ', allagarsiussat tamanut ammasut akuerineqanngillat');

// ---- groupCreate.proposalOneSubGroup ----
// da (upstream, compiled): (name) => `Undergruppen ${name}`
// en (upstream, compiled): (name) => `The subgroup ${name}`
// kl (upstream, compiled): (name) => `Undergruppen ${name}`
String _daProposalOneSubGroup(String name) => 'Undergruppen $name';
String _enProposalOneSubGroup(String name) => 'The subgroup $name';
String _klProposalOneSubGroup(String name) => 'Eqimattaq ataaniittoq: $name';

// ---- groupCreate.proposalSubGroups ----
// da (upstream, compiled): (names) => `Undergrupperne ${list(names, "og")}`
// en (upstream, compiled): (names) => `The subgroups ${list(names, "and")}`
// kl (upstream, compiled): (names) => `Undergrupperne ${list(names, "og")}`
String _daProposalSubGroups(List<String> names) =>
    'Undergrupperne ${_list(names, 'og')}';
String _enProposalSubGroups(List<String> names) =>
    'The subgroups ${_list(names, 'and')}';
String _klProposalSubGroups(List<String> names) =>
    'Eqimattat ataaniittut: ${_list(names, 'aamma')}';

// ---- groupCreate.inviteCreated ----
// da (upstream, compiled): (name) => `${name} er oprettet`
// en (upstream, compiled): (name) => `${name} has been created`
// kl (upstream, compiled): (name) => `${name} er oprettet`
String _daInviteCreated(String name) => '$name er oprettet';
String _enInviteCreated(String name) => '$name has been created';
String _klInviteCreated(String name) => '$name: pilersinneqarpoq';
