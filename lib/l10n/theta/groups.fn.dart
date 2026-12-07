// HAND-WRITTEN Dart ports of the function messages in groups.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groups.dart';

typedef GroupsBackToNamedFn = String Function(Object? a0);
typedef GroupsNoGroupNamedFn = String Function(Object? a0);
typedef GroupsSortPostsByFn = String Function(Object? a0);
typedef GroupsMembersTitleFn = String Function(Object? a0);
typedef GroupsEventsTitleFn = String Function(Object? a0);
typedef GroupsGalleryTitleFn = String Function(Object? a0);
typedef GroupsAboutTitleFn = String Function(Object? a0);
typedef GroupsSubGroupsTitleFn = String Function(Object? a0);
typedef GroupsPlayVideoFn = String Function(Object? a0);
typedef GroupsMatchCountFn = String Function(Object? a0, Object? a1);
typedef GroupsSubGroupCountFn = String Function(Object? a0);
typedef GroupsNoSubGroupsMatchFn = String Function(Object? a0);

// ---- groups.backToNamed ----
// da (upstream, compiled): (name) => name
// en (upstream, compiled): (name) => name
// kl (upstream, compiled): (name) => name
String _daBackToNamed(Object? a0) => todoMessage('groups.backToNamed', [a0]);
String _enBackToNamed(Object? a0) => todoMessage('groups.backToNamed', [a0]);
String _klBackToNamed(Object? a0) => todoMessage('groups.backToNamed', [a0]);

// ---- groups.noGroupNamed ----
// da (upstream, compiled): (query) => `Ingen af dine grupper hedder \u201C${query}\u201D.`
// en (upstream, compiled): (query) => `None of your groups is called \u201C${query}\u201D.`
// kl (upstream, compiled): (query) => `Eqimattatit \u201C${query}\u201D-mik ateqanngillat.`
String _daNoGroupNamed(Object? a0) => todoMessage('groups.noGroupNamed', [a0]);
String _enNoGroupNamed(Object? a0) => todoMessage('groups.noGroupNamed', [a0]);
String _klNoGroupNamed(Object? a0) => todoMessage('groups.noGroupNamed', [a0]);

// ---- groups.sortPostsBy ----
// da (upstream, compiled): (order) => `Sort\xE9r opslag: ${order}`
// en (upstream, compiled): (order) => `Sort posts: ${order}`
// kl (upstream, compiled): (order) => `Allagarsiussat tulleriiaakkit: ${order}`
String _daSortPostsBy(Object? a0) => todoMessage('groups.sortPostsBy', [a0]);
String _enSortPostsBy(Object? a0) => todoMessage('groups.sortPostsBy', [a0]);
String _klSortPostsBy(Object? a0) => todoMessage('groups.sortPostsBy', [a0]);

// ---- groups.membersTitle ----
// da (upstream, compiled): (group) => `Medlemmer \u2014 ${group}`
// en (upstream, compiled): (group) => `Members \u2014 ${group}`
// kl (upstream, compiled): (group) => `Ilaasortat \u2014 ${group}`
String _daMembersTitle(Object? a0) => todoMessage('groups.membersTitle', [a0]);
String _enMembersTitle(Object? a0) => todoMessage('groups.membersTitle', [a0]);
String _klMembersTitle(Object? a0) => todoMessage('groups.membersTitle', [a0]);

// ---- groups.eventsTitle ----
// da (upstream, compiled): (group) => `Begivenheder \u2014 ${group}`
// en (upstream, compiled): (group) => `Events \u2014 ${group}`
// kl (upstream, compiled): (group) => `Pisussat \u2014 ${group}`
String _daEventsTitle(Object? a0) => todoMessage('groups.eventsTitle', [a0]);
String _enEventsTitle(Object? a0) => todoMessage('groups.eventsTitle', [a0]);
String _klEventsTitle(Object? a0) => todoMessage('groups.eventsTitle', [a0]);

// ---- groups.galleryTitle ----
// da (upstream, compiled): (group) => `Galleri \u2014 ${group}`
// en (upstream, compiled): (group) => `Gallery \u2014 ${group}`
// kl (upstream, compiled): (group) => `Assit \u2014 ${group}`
String _daGalleryTitle(Object? a0) => todoMessage('groups.galleryTitle', [a0]);
String _enGalleryTitle(Object? a0) => todoMessage('groups.galleryTitle', [a0]);
String _klGalleryTitle(Object? a0) => todoMessage('groups.galleryTitle', [a0]);

// ---- groups.aboutTitle ----
// da (upstream, compiled): (group) => `Om \u2014 ${group}`
// en (upstream, compiled): (group) => `About \u2014 ${group}`
// kl (upstream, compiled): (group) => `Pillugu \u2014 ${group}`
String _daAboutTitle(Object? a0) => todoMessage('groups.aboutTitle', [a0]);
String _enAboutTitle(Object? a0) => todoMessage('groups.aboutTitle', [a0]);
String _klAboutTitle(Object? a0) => todoMessage('groups.aboutTitle', [a0]);

// ---- groups.subGroupsTitle ----
// da (upstream, compiled): (group) => `Undergrupper \u2014 ${group}`
// en (upstream, compiled): (group) => `Subgroups \u2014 ${group}`
// kl (upstream, compiled): (group) => `Eqimattat ataaniittut \u2014 ${group}`
String _daSubGroupsTitle(Object? a0) => todoMessage('groups.subGroupsTitle', [a0]);
String _enSubGroupsTitle(Object? a0) => todoMessage('groups.subGroupsTitle', [a0]);
String _klSubGroupsTitle(Object? a0) => todoMessage('groups.subGroupsTitle', [a0]);

// ---- groups.playVideo ----
// da (upstream, compiled): (filename) => `Afspil video: ${filename}`
// en (upstream, compiled): (filename) => `Play video: ${filename}`
// kl (upstream, compiled): (filename) => `Video isiginnaaruk: ${filename}`
String _daPlayVideo(Object? a0) => todoMessage('groups.playVideo', [a0]);
String _enPlayVideo(Object? a0) => todoMessage('groups.playVideo', [a0]);
String _klPlayVideo(Object? a0) => todoMessage('groups.playVideo', [a0]);

// ---- groups.matchCount ----
// da (upstream, compiled): (n, more) => `${n}${more ? "+" : ""} match`
// en (upstream, compiled): (n, more) => `${n}${more ? "+" : ""} ${n === 1 && !more ? "match" : "matches"}`
// kl (upstream, compiled): (n, more) => `Naapertuuttut ${n}${more ? "+" : ""}`
String _daMatchCount(Object? a0, Object? a1) => todoMessage('groups.matchCount', [a0, a1]);
String _enMatchCount(Object? a0, Object? a1) => todoMessage('groups.matchCount', [a0, a1]);
String _klMatchCount(Object? a0, Object? a1) => todoMessage('groups.matchCount', [a0, a1]);

// ---- groups.subGroupCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 undergruppe" : `${n} undergrupper`
// en (upstream, compiled): (n) => n === 1 ? "1 subgroup" : `${n} subgroups`
// kl (upstream, compiled): (n) => n === 1 ? "eqimattat ataaniittut 1" : `eqimattat ataaniittut ${n}`
String _daSubGroupCount(Object? a0) => todoMessage('groups.subGroupCount', [a0]);
String _enSubGroupCount(Object? a0) => todoMessage('groups.subGroupCount', [a0]);
String _klSubGroupCount(Object? a0) => todoMessage('groups.subGroupCount', [a0]);

// ---- groups.noSubGroupsMatch ----
// da (upstream, compiled): (query) => `Ingen undergrupper matcher \u201C${query}\u201D.`
// en (upstream, compiled): (query) => `No subgroups match \u201C${query}\u201D.`
// kl (upstream, compiled): (query) => `\u201C${klCase(query, "-mi", "-imi")}\u201D eqimattat ataaniittunik tulluartoqanngilaq.`
String _daNoSubGroupsMatch(Object? a0) => todoMessage('groups.noSubGroupsMatch', [a0]);
String _enNoSubGroupsMatch(Object? a0) => todoMessage('groups.noSubGroupsMatch', [a0]);
String _klNoSubGroupsMatch(Object? a0) => todoMessage('groups.noSubGroupsMatch', [a0]);
