// HAND-WRITTEN Dart ports of the function messages in cGroup.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group.dart';

/// [level] is a group's `privacyLevel`: public_group, private_group or
/// secret_group.
typedef CGroupPrivacyFn = String Function(String level);
typedef CGroupSubGroupOfFn = String Function(String name);
typedef CGroupGroupCardForFn = String Function(String name);
typedef CGroupSortGroupsByFn = String Function(String order);
typedef CGroupSortGroupsByPublicFn = String Function(String order);
typedef CGroupGroupWordFn = String Function(num n);
typedef CGroupOpenGroupFn = String Function(String name);

/// [count] is [n] formatted for display.
typedef CGroupWithoutLocationFn = String Function(num n, String count);
typedef CGroupSubGroupWordFn = String Function(num n);
typedef CGroupSubGroupsWithoutLocationFn = String Function(num n, String count);
typedef CGroupWelcomeGreetingFromFn = String Function(String group);
typedef CGroupWelcomeToFn = String Function(String group);

/// Makes the link to the group settings from its label.
typedef CGroupSettingsLinkFn = RichSpan Function(String label);
typedef CGroupNoDescriptionYetFn = RichMsg Function(
  CGroupSettingsLinkFn settingsLink,
);
typedef CGroupShowAllGroupsFn = String Function(num n);
typedef CGroupCreatedFn = String Function(String monthYear);

/// Allative ("to X") on a name.
String _toName(String name) => klCase(name, '-mut', '-imut');

// ---- cGroup.privacy ----
String _daPrivacy(String level) =>
    const {
      'public_group': 'Offentlig',
      'private_group': 'Privat',
      'secret_group': 'Skjult',
    }[level] ??
    level;
String _enPrivacy(String level) =>
    const {
      'public_group': 'Public',
      'private_group': 'Private',
      'secret_group': 'Hidden',
    }[level] ??
    level;
String _klPrivacy(String level) =>
    const {
      'public_group': 'Tamanut ammasoq',
      'private_group': 'Matoqqasoq',
      'secret_group': 'Toqqortaq',
    }[level] ??
    level;

// ---- cGroup.subGroupOf ----
String _daSubGroupOf(String name) => 'Undergruppe af $name';
String _enSubGroupOf(String name) => 'Subgroup of $name';
String _klSubGroupOf(String name) => '$name: eqimattap ataaniittoq';

// ---- cGroup.groupCardFor ----
String _daGroupCardFor(String name) => 'Gruppekort for $name';
String _enGroupCardFor(String name) => 'Group card for $name';
String _klGroupCardFor(String name) => 'Eqimattap allagartaa: $name';

// ---- cGroup.sortGroupsBy ----
String _daSortGroupsBy(String order) => 'Sortér grupper: $order';
String _enSortGroupsBy(String order) => 'Sort groups: $order';
String _klSortGroupsBy(String order) => 'Eqimattat tulleriiaakkit: $order';

// ---- cGroup.sortGroupsByPublic ----
String _daSortGroupsByPublic(String order) =>
    'Sortér grupper: $order, kun offentlige';
String _enSortGroupsByPublic(String order) =>
    'Sort groups: $order, public only';
String _klSortGroupsByPublic(String order) =>
    'Eqimattat tulleriiaakkit: $order, tamanut ammasut kisiisa';

// ---- cGroup.groupWord ----
String _daGroupWord(num n) => n == 1 ? 'gruppe' : 'grupper';
String _enGroupWord(num n) => n == 1 ? 'group' : 'groups';
String _klGroupWord(num n) => 'eqimattat';

// ---- cGroup.openGroup ----
String _daOpenGroup(String name) => 'Gå til $name';
String _enOpenGroup(String name) => 'Go to $name';
String _klOpenGroup(String name) => klCase(name, '-mukarit', '-imukarit');

// ---- cGroup.withoutLocation ----
String _daWithoutLocation(num n, String count) => '$count har ingen placering';
String _enWithoutLocation(num n, String count) =>
    n == 1 ? '$count has no location' : '$count have no location';
String _klWithoutLocation(num n, String count) =>
    '${klCase(count, '-mut', '-imut')} inissiiffissaqanngilaq';

// ---- cGroup.subGroupWord ----
String _daSubGroupWord(num n) => n == 1 ? 'undergruppe' : 'undergrupper';
String _enSubGroupWord(num n) => n == 1 ? 'subgroup' : 'subgroups';
String _klSubGroupWord(num n) => 'eqimattat ataaniittut';

// ---- cGroup.subGroupsWithoutLocation ----
String _daSubGroupsWithoutLocation(num n, String count) =>
    '$count ${n == 1 ? 'undergruppe' : 'undergrupper'} har ingen placering';
String _enSubGroupsWithoutLocation(num n, String count) => n == 1
    ? '$count subgroup has no location'
    : '$count subgroups have no location';
String _klSubGroupsWithoutLocation(num n, String count) => n == 1
    ? 'Eqimattap ataaniittoq $count inissiiffeqanngilaq'
    : 'Eqimattat ataaniittut $count inissiiffeqanngillat';

// ---- cGroup.welcomeGreetingFrom ----
String _daWelcomeGreetingFrom(String group) => 'Velkomsthilsen fra $group';
String _enWelcomeGreetingFrom(String group) => 'Welcome message from $group';
String _klWelcomeGreetingFrom(String group) => '$group: tikilluaqqusissut';

// ---- cGroup.welcomeTo ----
String _daWelcomeTo(String group) => 'Velkommen til $group';
String _enWelcomeTo(String group) => 'Welcome to $group';
String _klWelcomeTo(String group) => '${_toName(group)} tikilluarit';

// ---- cGroup.noDescriptionYet ----
RichMsg _daNoDescriptionYet(CGroupSettingsLinkFn settingsLink) => RichMsg([
  const RichSpan.text('Gruppen har ingen beskrivelse endnu. Skriv en under '),
  settingsLink('Gruppeindstillinger'),
  const RichSpan.text('.'),
]);
RichMsg _enNoDescriptionYet(CGroupSettingsLinkFn settingsLink) => RichMsg([
  const RichSpan.text('The group has no description yet. Write one under '),
  settingsLink('Group settings'),
  const RichSpan.text('.'),
]);
RichMsg _klNoDescriptionYet(CGroupSettingsLinkFn settingsLink) => RichMsg([
  const RichSpan.text('Eqimattat suli nassuiaateqanngillat. '),
  settingsLink('Eqimattat inissiiffii'),
  const RichSpan.text(' ataani allagit.'),
]);

// ---- cGroup.showAllGroups ----
String _daShowAllGroups(num n) => 'Vis alle $n grupper';
String _enShowAllGroups(num n) => 'Show all $n groups';
String _klShowAllGroups(num n) => 'Eqimattat $n-t tamaasa takukkit';

// ---- cGroup.created ----
String _daCreated(String monthYear) => 'Oprettet $monthYear';
String _enCreated(String monthYear) => 'Created $monthYear';
String _klCreated(String monthYear) => 'Pilersinneqarpoq $monthYear';
