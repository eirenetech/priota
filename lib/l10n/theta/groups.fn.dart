// HAND-WRITTEN Dart ports of the function messages in groups.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groups.dart';

typedef GroupsBackToNamedFn = String Function(String name);
typedef GroupsNoGroupNamedFn = String Function(String query);
typedef GroupsSortPostsByFn = String Function(String order);
typedef GroupsMembersTitleFn = String Function(String group);
typedef GroupsEventsTitleFn = String Function(String group);
typedef GroupsGalleryTitleFn = String Function(String group);
typedef GroupsAboutTitleFn = String Function(String group);
typedef GroupsSubGroupsTitleFn = String Function(String group);
typedef GroupsPlayVideoFn = String Function(String filename);
typedef GroupsMatchCountFn = String Function(num n, bool more);
typedef GroupsSubGroupCountFn = String Function(num n);
typedef GroupsNoSubGroupsMatchFn = String Function(String query);

// ---- groups.backToNamed ----
// da (upstream, compiled): (name) => name
// en (upstream, compiled): (name) => name
// kl (upstream, compiled): (name) => name
String _daBackToNamed(String name) => name;
String _enBackToNamed(String name) => name;
String _klBackToNamed(String name) => name;

// ---- groups.noGroupNamed ----
// da (upstream, compiled): (query) => `Ingen af dine grupper hedder \u201C${query}\u201D.`
// en (upstream, compiled): (query) => `None of your groups is called \u201C${query}\u201D.`
// kl (upstream, compiled): (query) => `Eqimattatit \u201C${query}\u201D-mik ateqanngillat.`
String _daNoGroupNamed(String query) =>
    'Ingen af dine grupper hedder “$query”.';
String _enNoGroupNamed(String query) =>
    'None of your groups is called “$query”.';
String _klNoGroupNamed(String query) =>
    'Eqimattatit “$query”-mik ateqanngillat.';

// ---- groups.sortPostsBy ----
// da (upstream, compiled): (order) => `Sort\xE9r opslag: ${order}`
// en (upstream, compiled): (order) => `Sort posts: ${order}`
// kl (upstream, compiled): (order) => `Allagarsiussat tulleriiaakkit: ${order}`
String _daSortPostsBy(String order) => 'Sortér opslag: $order';
String _enSortPostsBy(String order) => 'Sort posts: $order';
String _klSortPostsBy(String order) => 'Allagarsiussat tulleriiaakkit: $order';

// ---- groups.membersTitle ----
// da (upstream, compiled): (group) => `Medlemmer \u2014 ${group}`
// en (upstream, compiled): (group) => `Members \u2014 ${group}`
// kl (upstream, compiled): (group) => `Ilaasortat \u2014 ${group}`
String _daMembersTitle(String group) => 'Medlemmer — $group';
String _enMembersTitle(String group) => 'Members — $group';
String _klMembersTitle(String group) => 'Ilaasortat — $group';

// ---- groups.eventsTitle ----
// da (upstream, compiled): (group) => `Begivenheder \u2014 ${group}`
// en (upstream, compiled): (group) => `Events \u2014 ${group}`
// kl (upstream, compiled): (group) => `Pisussat \u2014 ${group}`
String _daEventsTitle(String group) => 'Begivenheder — $group';
String _enEventsTitle(String group) => 'Events — $group';
String _klEventsTitle(String group) => 'Pisussat — $group';

// ---- groups.galleryTitle ----
// da (upstream, compiled): (group) => `Galleri \u2014 ${group}`
// en (upstream, compiled): (group) => `Gallery \u2014 ${group}`
// kl (upstream, compiled): (group) => `Assit \u2014 ${group}`
String _daGalleryTitle(String group) => 'Galleri — $group';
String _enGalleryTitle(String group) => 'Gallery — $group';
String _klGalleryTitle(String group) => 'Assit — $group';

// ---- groups.aboutTitle ----
// da (upstream, compiled): (group) => `Om \u2014 ${group}`
// en (upstream, compiled): (group) => `About \u2014 ${group}`
// kl (upstream, compiled): (group) => `Pillugu \u2014 ${group}`
String _daAboutTitle(String group) => 'Om — $group';
String _enAboutTitle(String group) => 'About — $group';
String _klAboutTitle(String group) => 'Pillugu — $group';

// ---- groups.subGroupsTitle ----
// da (upstream, compiled): (group) => `Undergrupper \u2014 ${group}`
// en (upstream, compiled): (group) => `Subgroups \u2014 ${group}`
// kl (upstream, compiled): (group) => `Eqimattat ataaniittut \u2014 ${group}`
String _daSubGroupsTitle(String group) => 'Undergrupper — $group';
String _enSubGroupsTitle(String group) => 'Subgroups — $group';
String _klSubGroupsTitle(String group) => 'Eqimattat ataaniittut — $group';

// ---- groups.playVideo ----
// da (upstream, compiled): (filename) => `Afspil video: ${filename}`
// en (upstream, compiled): (filename) => `Play video: ${filename}`
// kl (upstream, compiled): (filename) => `Video isiginnaaruk: ${filename}`
String _daPlayVideo(String filename) => 'Afspil video: $filename';
String _enPlayVideo(String filename) => 'Play video: $filename';
String _klPlayVideo(String filename) => 'Video isiginnaaruk: $filename';

// ---- groups.matchCount ----
// da (upstream, compiled): (n, more) => `${n}${more ? "+" : ""} match`
// en (upstream, compiled): (n, more) => `${n}${more ? "+" : ""} ${n === 1 && !more ? "match" : "matches"}`
// kl (upstream, compiled): (n, more) => `Naapertuuttut ${n}${more ? "+" : ""}`
String _daMatchCount(num n, bool more) => '$n${more ? '+' : ''} match';
String _enMatchCount(num n, bool more) =>
    '$n${more ? '+' : ''} ${n == 1 && !more ? 'match' : 'matches'}';
String _klMatchCount(num n, bool more) => 'Naapertuuttut $n${more ? '+' : ''}';

// ---- groups.subGroupCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 undergruppe" : `${n} undergrupper`
// en (upstream, compiled): (n) => n === 1 ? "1 subgroup" : `${n} subgroups`
// kl (upstream, compiled): (n) => n === 1 ? "eqimattat ataaniittut 1" : `eqimattat ataaniittut ${n}`
String _daSubGroupCount(num n) => n == 1 ? '1 undergruppe' : '$n undergrupper';
String _enSubGroupCount(num n) => n == 1 ? '1 subgroup' : '$n subgroups';
String _klSubGroupCount(num n) =>
    n == 1 ? 'eqimattat ataaniittut 1' : 'eqimattat ataaniittut $n';

// ---- groups.noSubGroupsMatch ----
// da (upstream, compiled): (query) => `Ingen undergrupper matcher \u201C${query}\u201D.`
// en (upstream, compiled): (query) => `No subgroups match \u201C${query}\u201D.`
// kl (upstream, compiled): (query) => `\u201C${klCase(query, "-mi", "-imi")}\u201D eqimattat ataaniittunik tulluartoqanngilaq.`
String _daNoSubGroupsMatch(String query) =>
    'Ingen undergrupper matcher “$query”.';
String _enNoSubGroupsMatch(String query) => 'No subgroups match “$query”.';
String _klNoSubGroupsMatch(String query) =>
    '“${klCase(query, '-mi', '-imi')}” eqimattat ataaniittunik tulluartoqanngilaq.';
