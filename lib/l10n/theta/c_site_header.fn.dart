// HAND-WRITTEN Dart ports of the function messages in cSiteHeader.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_site_header.dart';

typedef CSiteHeaderUnreadInHeadingFn = String Function(Object? a0);
typedef CSiteHeaderNotificationsUnreadFn = String Function(Object? a0);
typedef CSiteHeaderMessagesUnreadFn = String Function(Object? a0);
typedef CSiteHeaderShowAllGroupsFn = String Function(Object? a0);

// ---- cSiteHeader.unreadInHeading ----
// da (upstream, compiled): (count) => `(${count} ul\xE6ste)`
// en (upstream, compiled): (count) => `(${count} unread)`
// kl (upstream, compiled): (count) => `(atuarneqanngitsut ${count})`
String _daUnreadInHeading(Object? a0) => todoMessage('cSiteHeader.unreadInHeading', [a0]);
String _enUnreadInHeading(Object? a0) => todoMessage('cSiteHeader.unreadInHeading', [a0]);
String _klUnreadInHeading(Object? a0) => todoMessage('cSiteHeader.unreadInHeading', [a0]);

// ---- cSiteHeader.notificationsUnread ----
// da (upstream, compiled): (n) => `Notifikationer, ${n} ${n === 1 ? "ul\xE6st" : "ul\xE6ste"}`
// en (upstream, compiled): (n) => `Notifications, ${n} unread`
// kl (upstream, compiled): (n) => n === 1 ? "Nalunaarutit, atuarneqanngitsoq 1" : `Nalunaarutit, atuarneqanngitsut ${n}`
String _daNotificationsUnread(Object? a0) => todoMessage('cSiteHeader.notificationsUnread', [a0]);
String _enNotificationsUnread(Object? a0) => todoMessage('cSiteHeader.notificationsUnread', [a0]);
String _klNotificationsUnread(Object? a0) => todoMessage('cSiteHeader.notificationsUnread', [a0]);

// ---- cSiteHeader.messagesUnread ----
// da (upstream, compiled): (n) => `Beskeder, ${n} ${n === 1 ? "ul\xE6st samtale" : "ul\xE6ste samtaler"}`
// en (upstream, compiled): (n) => `Messages, ${n} ${n === 1 ? "unread conversation" : "unread conversations"}`
// kl (upstream, compiled): (n) => n === 1 ? "Oqariartuutit, oqaloqatigiinneq 1 atuarneqanngitsoq" : `Oqariartuutit, oqaloqatigiinnerit ${n} atuarneqanngitsut`
String _daMessagesUnread(Object? a0) => todoMessage('cSiteHeader.messagesUnread', [a0]);
String _enMessagesUnread(Object? a0) => todoMessage('cSiteHeader.messagesUnread', [a0]);
String _klMessagesUnread(Object? a0) => todoMessage('cSiteHeader.messagesUnread', [a0]);

// ---- cSiteHeader.showAllGroups ----
// da (upstream, compiled): (n) => `Vis alle ${n} grupper`
// en (upstream, compiled): (n) => `Show all ${n} groups`
// kl (upstream, compiled): (n) => `Eqimattat ${n} tamaasa takukkit`
String _daShowAllGroups(Object? a0) => todoMessage('cSiteHeader.showAllGroups', [a0]);
String _enShowAllGroups(Object? a0) => todoMessage('cSiteHeader.showAllGroups', [a0]);
String _klShowAllGroups(Object? a0) => todoMessage('cSiteHeader.showAllGroups', [a0]);
