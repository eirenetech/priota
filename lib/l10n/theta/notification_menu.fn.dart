// HAND-WRITTEN Dart ports of the function messages in notificationMenu.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'notification_menu.dart';

typedef NotificationMenuActionsFn = String Function(Object? a0);
typedef NotificationMenuCategoryEverywhereFn = String Function(Object? a0);
typedef NotificationMenuThisPostFn = String Function(Object? a0);
typedef NotificationMenuTheEventFn = String Function(Object? a0);
typedef NotificationMenuTheGroupFn = String Function(Object? a0);

// ---- notificationMenu.actions ----
// da (upstream, compiled): (row) => `Handlinger for notifikationen: ${row}`
// en (upstream, compiled): (row) => `Actions for the notification: ${row}`
// kl (upstream, compiled): (row) => `Nalunaarummut iliuutsit: ${row}`
String _daActions(Object? a0) => todoMessage('notificationMenu.actions', [a0]);
String _enActions(Object? a0) => todoMessage('notificationMenu.actions', [a0]);
String _klActions(Object? a0) => todoMessage('notificationMenu.actions', [a0]);

// ---- notificationMenu.categoryEverywhere ----
// da (upstream, compiled): (type) => `${type} (alle steder)`
// en (upstream, compiled): (type) => `${type} (everywhere)`
// kl (upstream, compiled): (type) => `${type} (sumi tamaani)`
String _daCategoryEverywhere(Object? a0) => todoMessage('notificationMenu.categoryEverywhere', [a0]);
String _enCategoryEverywhere(Object? a0) => todoMessage('notificationMenu.categoryEverywhere', [a0]);
String _klCategoryEverywhere(Object? a0) => todoMessage('notificationMenu.categoryEverywhere', [a0]);

// ---- notificationMenu.thisPost ----
// da (upstream, compiled): (excerpt) => excerpt ? `Dette opslag: \u201C${excerpt}\u201D` : "Dette opslag"
// en (upstream, compiled): (excerpt) => excerpt ? `This post: \u201C${excerpt}\u201D` : "This post"
// kl (upstream, compiled): (excerpt) => excerpt ? `Allagarsiussaq una: \u201C${excerpt}\u201D` : "Allagarsiussaq una"
String _daThisPost(Object? a0) => todoMessage('notificationMenu.thisPost', [a0]);
String _enThisPost(Object? a0) => todoMessage('notificationMenu.thisPost', [a0]);
String _klThisPost(Object? a0) => todoMessage('notificationMenu.thisPost', [a0]);

// ---- notificationMenu.theEvent ----
// da (upstream, compiled): (title) => `Begivenheden: ${title}`
// en (upstream, compiled): (title) => `The event: ${title}`
// kl (upstream, compiled): (title) => `Pisussaq: ${title}`
String _daTheEvent(Object? a0) => todoMessage('notificationMenu.theEvent', [a0]);
String _enTheEvent(Object? a0) => todoMessage('notificationMenu.theEvent', [a0]);
String _klTheEvent(Object? a0) => todoMessage('notificationMenu.theEvent', [a0]);

// ---- notificationMenu.theGroup ----
// da (upstream, compiled): (name) => `Gruppen: ${name}`
// en (upstream, compiled): (name) => `The group: ${name}`
// kl (upstream, compiled): (name) => `Eqimattaq: ${name}`
String _daTheGroup(Object? a0) => todoMessage('notificationMenu.theGroup', [a0]);
String _enTheGroup(Object? a0) => todoMessage('notificationMenu.theGroup', [a0]);
String _klTheGroup(Object? a0) => todoMessage('notificationMenu.theGroup', [a0]);
