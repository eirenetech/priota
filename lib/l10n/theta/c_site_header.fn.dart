// HAND-WRITTEN Dart ports of the function messages in cSiteHeader.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_site_header.dart';

/// [count] is a number or a string such as `99+` (upstream `number | string`).
typedef CSiteHeaderUnreadInHeadingFn = String Function(Object count);
typedef CSiteHeaderNotificationsUnreadFn = String Function(num n);
typedef CSiteHeaderMessagesUnreadFn = String Function(num n);
typedef CSiteHeaderShowAllGroupsFn = String Function(num n);

// ---- cSiteHeader.unreadInHeading ----
String _daUnreadInHeading(Object count) => '($count ulæste)';
String _enUnreadInHeading(Object count) => '($count unread)';
String _klUnreadInHeading(Object count) => '(atuarneqanngitsut $count)';

// ---- cSiteHeader.notificationsUnread ----
String _daNotificationsUnread(num n) =>
    'Notifikationer, $n ${n == 1 ? 'ulæst' : 'ulæste'}';
String _enNotificationsUnread(num n) => 'Notifications, $n unread';
String _klNotificationsUnread(num n) => n == 1
    ? 'Nalunaarutit, atuarneqanngitsoq 1'
    : 'Nalunaarutit, atuarneqanngitsut $n';

// ---- cSiteHeader.messagesUnread ----
String _daMessagesUnread(num n) =>
    'Beskeder, $n ${n == 1 ? 'ulæst samtale' : 'ulæste samtaler'}';
String _enMessagesUnread(num n) =>
    'Messages, $n ${n == 1 ? 'unread conversation' : 'unread conversations'}';
String _klMessagesUnread(num n) => n == 1
    ? 'Oqariartuutit, oqaloqatigiinneq 1 atuarneqanngitsoq'
    : 'Oqariartuutit, oqaloqatigiinnerit $n atuarneqanngitsut';

// ---- cSiteHeader.showAllGroups ----
String _daShowAllGroups(num n) => 'Vis alle $n grupper';
String _enShowAllGroups(num n) => 'Show all $n groups';
String _klShowAllGroups(num n) => 'Eqimattat $n tamaasa takukkit';
