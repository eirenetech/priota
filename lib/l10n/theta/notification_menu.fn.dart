// HAND-WRITTEN Dart ports of the function messages in notificationMenu.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'notification_menu.dart';

typedef NotificationMenuActionsFn = String Function(String row);
typedef NotificationMenuCategoryEverywhereFn = String Function(String type);
typedef NotificationMenuThisPostFn = String Function(String? excerpt);
typedef NotificationMenuTheEventFn = String Function(String title);
typedef NotificationMenuTheGroupFn = String Function(String name);

// ---- notificationMenu.actions ----
// da (upstream, compiled): (row) => `Handlinger for notifikationen: ${row}`
// en (upstream, compiled): (row) => `Actions for the notification: ${row}`
// kl (upstream, compiled): (row) => `Nalunaarummut iliuutsit: ${row}`
String _daActions(String row) => 'Handlinger for notifikationen: $row';
String _enActions(String row) => 'Actions for the notification: $row';
String _klActions(String row) => 'Nalunaarummut iliuutsit: $row';

// ---- notificationMenu.categoryEverywhere ----
// da (upstream, compiled): (type) => `${type} (alle steder)`
// en (upstream, compiled): (type) => `${type} (everywhere)`
// kl (upstream, compiled): (type) => `${type} (sumi tamaani)`
String _daCategoryEverywhere(String type) => '$type (alle steder)';
String _enCategoryEverywhere(String type) => '$type (everywhere)';
String _klCategoryEverywhere(String type) => '$type (sumi tamaani)';

// ---- notificationMenu.thisPost ----
// da (upstream, compiled): (excerpt) => excerpt ? `Dette opslag: \u201C${excerpt}\u201D` : "Dette opslag"
// en (upstream, compiled): (excerpt) => excerpt ? `This post: \u201C${excerpt}\u201D` : "This post"
// kl (upstream, compiled): (excerpt) => excerpt ? `Allagarsiussaq una: \u201C${excerpt}\u201D` : "Allagarsiussaq una"
String _daThisPost(String? excerpt) => excerpt != null && excerpt.isNotEmpty
    ? 'Dette opslag: “$excerpt”'
    : 'Dette opslag';
String _enThisPost(String? excerpt) => excerpt != null && excerpt.isNotEmpty
    ? 'This post: “$excerpt”'
    : 'This post';
String _klThisPost(String? excerpt) => excerpt != null && excerpt.isNotEmpty
    ? 'Allagarsiussaq una: “$excerpt”'
    : 'Allagarsiussaq una';

// ---- notificationMenu.theEvent ----
// da (upstream, compiled): (title) => `Begivenheden: ${title}`
// en (upstream, compiled): (title) => `The event: ${title}`
// kl (upstream, compiled): (title) => `Pisussaq: ${title}`
String _daTheEvent(String title) => 'Begivenheden: $title';
String _enTheEvent(String title) => 'The event: $title';
String _klTheEvent(String title) => 'Pisussaq: $title';

// ---- notificationMenu.theGroup ----
// da (upstream, compiled): (name) => `Gruppen: ${name}`
// en (upstream, compiled): (name) => `The group: ${name}`
// kl (upstream, compiled): (name) => `Eqimattaq: ${name}`
String _daTheGroup(String name) => 'Gruppen: $name';
String _enTheGroup(String name) => 'The group: $name';
String _klTheGroup(String name) => 'Eqimattaq: $name';
