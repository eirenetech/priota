// HAND-WRITTEN Dart ports of the function messages in cGroup.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group.dart';

typedef CGroupPrivacyFn = String Function(Object? a0);
typedef CGroupSubGroupOfFn = String Function(Object? a0);
typedef CGroupGroupCardForFn = String Function(Object? a0);
typedef CGroupSortGroupsByFn = String Function(Object? a0);
typedef CGroupSortGroupsByPublicFn = String Function(Object? a0);
typedef CGroupGroupWordFn = String Function(Object? a0);
typedef CGroupOpenGroupFn = String Function(Object? a0);
typedef CGroupWithoutLocationFn = String Function(Object? a0, Object? a1);
typedef CGroupSubGroupWordFn = String Function(Object? a0);
typedef CGroupSubGroupsWithoutLocationFn = String Function(Object? a0, Object? a1);
typedef CGroupWelcomeGreetingFromFn = String Function(Object? a0);
typedef CGroupWelcomeToFn = String Function(Object? a0);
typedef CGroupNoDescriptionYetFn = String Function(Object? a0);
typedef CGroupShowAllGroupsFn = String Function(Object? a0);
typedef CGroupCreatedFn = String Function(Object? a0);

// ---- cGroup.privacy ----
// da (upstream, compiled): (level) => PRIVACY_DA[level]
// en (upstream, compiled): (level) => PRIVACY_EN[level]
// kl (upstream, compiled): (level) => PRIVACY_KL[level]
String _daPrivacy(Object? a0) => todoMessage('cGroup.privacy', [a0]);
String _enPrivacy(Object? a0) => todoMessage('cGroup.privacy', [a0]);
String _klPrivacy(Object? a0) => todoMessage('cGroup.privacy', [a0]);

// ---- cGroup.subGroupOf ----
// da (upstream, compiled): (name) => `Undergruppe af ${name}`
// en (upstream, compiled): (name) => `Subgroup of ${name}`
// kl (upstream, compiled): (name) => `${name}: eqimattap ataaniittoq`
String _daSubGroupOf(Object? a0) => todoMessage('cGroup.subGroupOf', [a0]);
String _enSubGroupOf(Object? a0) => todoMessage('cGroup.subGroupOf', [a0]);
String _klSubGroupOf(Object? a0) => todoMessage('cGroup.subGroupOf', [a0]);

// ---- cGroup.groupCardFor ----
// da (upstream, compiled): (name) => `Gruppekort for ${name}`
// en (upstream, compiled): (name) => `Group card for ${name}`
// kl (upstream, compiled): (name) => `Eqimattap allagartaa: ${name}`
String _daGroupCardFor(Object? a0) => todoMessage('cGroup.groupCardFor', [a0]);
String _enGroupCardFor(Object? a0) => todoMessage('cGroup.groupCardFor', [a0]);
String _klGroupCardFor(Object? a0) => todoMessage('cGroup.groupCardFor', [a0]);

// ---- cGroup.sortGroupsBy ----
// da (upstream, compiled): (order) => `Sort\xE9r grupper: ${order}`
// en (upstream, compiled): (order) => `Sort groups: ${order}`
// kl (upstream, compiled): (order) => `Eqimattat tulleriiaakkit: ${order}`
String _daSortGroupsBy(Object? a0) => todoMessage('cGroup.sortGroupsBy', [a0]);
String _enSortGroupsBy(Object? a0) => todoMessage('cGroup.sortGroupsBy', [a0]);
String _klSortGroupsBy(Object? a0) => todoMessage('cGroup.sortGroupsBy', [a0]);

// ---- cGroup.sortGroupsByPublic ----
// da (upstream, compiled): (order) => `Sort\xE9r grupper: ${order}, kun offentlige`
// en (upstream, compiled): (order) => `Sort groups: ${order}, public only`
// kl (upstream, compiled): (order) => `Eqimattat tulleriiaakkit: ${order}, tamanut ammasut kisiisa`
String _daSortGroupsByPublic(Object? a0) => todoMessage('cGroup.sortGroupsByPublic', [a0]);
String _enSortGroupsByPublic(Object? a0) => todoMessage('cGroup.sortGroupsByPublic', [a0]);
String _klSortGroupsByPublic(Object? a0) => todoMessage('cGroup.sortGroupsByPublic', [a0]);

// ---- cGroup.groupWord ----
// da (upstream, compiled): (n) => n === 1 ? "gruppe" : "grupper"
// en (upstream, compiled): (n) => n === 1 ? "group" : "groups"
// kl (upstream, compiled): () => "eqimattat"
String _daGroupWord(Object? a0) => todoMessage('cGroup.groupWord', [a0]);
String _enGroupWord(Object? a0) => todoMessage('cGroup.groupWord', [a0]);
String _klGroupWord(Object? a0) => todoMessage('cGroup.groupWord', [a0]);

// ---- cGroup.openGroup ----
// da (upstream, compiled): (name) => `G\xE5 til ${name}`
// en (upstream, compiled): (name) => `Go to ${name}`
// kl (upstream, compiled): (name) => klCase(name, "-mukarit", "-imukarit")
String _daOpenGroup(Object? a0) => todoMessage('cGroup.openGroup', [a0]);
String _enOpenGroup(Object? a0) => todoMessage('cGroup.openGroup', [a0]);
String _klOpenGroup(Object? a0) => todoMessage('cGroup.openGroup', [a0]);

// ---- cGroup.withoutLocation ----
// da (upstream, compiled): (n, count) => `${count} har ingen placering`
// en (upstream, compiled): (n, count) => n === 1 ? `${count} has no location` : `${count} have no location`
// kl (upstream, compiled): (n, count) => `${count} har ingen placering`
String _daWithoutLocation(Object? a0, Object? a1) => todoMessage('cGroup.withoutLocation', [a0, a1]);
String _enWithoutLocation(Object? a0, Object? a1) => todoMessage('cGroup.withoutLocation', [a0, a1]);
String _klWithoutLocation(Object? a0, Object? a1) => todoMessage('cGroup.withoutLocation', [a0, a1]);

// ---- cGroup.subGroupWord ----
// da (upstream, compiled): (n) => n === 1 ? "undergruppe" : "undergrupper"
// en (upstream, compiled): (n) => n === 1 ? "subgroup" : "subgroups"
// kl (upstream, compiled): () => "eqimattat ataaniittut"
String _daSubGroupWord(Object? a0) => todoMessage('cGroup.subGroupWord', [a0]);
String _enSubGroupWord(Object? a0) => todoMessage('cGroup.subGroupWord', [a0]);
String _klSubGroupWord(Object? a0) => todoMessage('cGroup.subGroupWord', [a0]);

// ---- cGroup.subGroupsWithoutLocation ----
// da (upstream, compiled): (n, count) => `${count} ${n === 1 ? "undergruppe" : "undergrupper"} har ingen placering`
// en (upstream, compiled): (n, count) => n === 1 ? `${count} subgroup has no location` : `${count} subgroups have no location`
// kl (upstream, compiled): (n, count) => n === 1 ? `Eqimattap ataaniittoq ${count} inissiiffeqanngilaq` : `Eqimattat ataaniittut ${count} inissiiffeqanngillat`
String _daSubGroupsWithoutLocation(Object? a0, Object? a1) => todoMessage('cGroup.subGroupsWithoutLocation', [a0, a1]);
String _enSubGroupsWithoutLocation(Object? a0, Object? a1) => todoMessage('cGroup.subGroupsWithoutLocation', [a0, a1]);
String _klSubGroupsWithoutLocation(Object? a0, Object? a1) => todoMessage('cGroup.subGroupsWithoutLocation', [a0, a1]);

// ---- cGroup.welcomeGreetingFrom ----
// da (upstream, compiled): (group) => `Velkomsthilsen fra ${group}`
// en (upstream, compiled): (group) => `Welcome message from ${group}`
// kl (upstream, compiled): (group) => `${group}: tikilluaqqusissut`
String _daWelcomeGreetingFrom(Object? a0) => todoMessage('cGroup.welcomeGreetingFrom', [a0]);
String _enWelcomeGreetingFrom(Object? a0) => todoMessage('cGroup.welcomeGreetingFrom', [a0]);
String _klWelcomeGreetingFrom(Object? a0) => todoMessage('cGroup.welcomeGreetingFrom', [a0]);

// ---- cGroup.welcomeTo ----
// da (upstream, compiled): (group) => `Velkommen til ${group}`
// en (upstream, compiled): (group) => `Welcome to ${group}`
// kl (upstream, compiled): (group) => `${toName(group)} tikilluarit`
String _daWelcomeTo(Object? a0) => todoMessage('cGroup.welcomeTo', [a0]);
String _enWelcomeTo(Object? a0) => todoMessage('cGroup.welcomeTo', [a0]);
String _klWelcomeTo(Object? a0) => todoMessage('cGroup.welcomeTo', [a0]);

// ---- cGroup.noDescriptionYet ----
// da (upstream, compiled): (settingsLink) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Gruppen har ingen beskrivelse endnu. Skriv en under ", settingsLink("Gruppeindstillinger"), "." ] })
// en (upstream, compiled): (settingsLink) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "The group has no description yet. Write one under ", settingsLink("Group settings"), "." ] })
// kl (upstream, compiled): (settingsLink) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattat suli nassuiaateqanngillat. ", settingsLink("Eqimattat inissiiffii"), " ataani allagit." ] })
String _daNoDescriptionYet(Object? a0) => todoMessage('cGroup.noDescriptionYet', [a0]);
String _enNoDescriptionYet(Object? a0) => todoMessage('cGroup.noDescriptionYet', [a0]);
String _klNoDescriptionYet(Object? a0) => todoMessage('cGroup.noDescriptionYet', [a0]);

// ---- cGroup.showAllGroups ----
// da (upstream, compiled): (n) => `Vis alle ${n} grupper`
// en (upstream, compiled): (n) => `Show all ${n} groups`
// kl (upstream, compiled): (n) => `Eqimattat ${n}-t tamaasa takukkit`
String _daShowAllGroups(Object? a0) => todoMessage('cGroup.showAllGroups', [a0]);
String _enShowAllGroups(Object? a0) => todoMessage('cGroup.showAllGroups', [a0]);
String _klShowAllGroups(Object? a0) => todoMessage('cGroup.showAllGroups', [a0]);

// ---- cGroup.created ----
// da (upstream, compiled): (monthYear) => `Oprettet ${monthYear}`
// en (upstream, compiled): (monthYear) => `Created ${monthYear}`
// kl (upstream, compiled): (monthYear) => `Pilersinneqarpoq ${monthYear}`
String _daCreated(Object? a0) => todoMessage('cGroup.created', [a0]);
String _enCreated(Object? a0) => todoMessage('cGroup.created', [a0]);
String _klCreated(Object? a0) => todoMessage('cGroup.created', [a0]);
