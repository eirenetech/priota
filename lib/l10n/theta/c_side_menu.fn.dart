// HAND-WRITTEN Dart ports of the function messages in cSideMenu.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_side_menu.dart';

typedef CSideMenuInvitationToFn = String Function(Object? a0);
typedef CSideMenuManageGroupFn = String Function(Object? a0);
typedef CSideMenuManageGroupWaitingFn = String Function(Object? a0, Object? a1);
typedef CSideMenuUnreadFn = String Function(Object? a0);
typedef CSideMenuMoveGroupFn = String Function(Object? a0);
typedef CSideMenuMovedFn = String Function(Object? a0, Object? a1, Object? a2);

// ---- cSideMenu.invitationTo ----
// da (upstream, compiled): (name) => `Invitation til ${name}`
// en (upstream, compiled): (name) => `Invitation to ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-mut", "-imut")} qaaqqusissut`
String _daInvitationTo(Object? a0) => todoMessage('cSideMenu.invitationTo', [a0]);
String _enInvitationTo(Object? a0) => todoMessage('cSideMenu.invitationTo', [a0]);
String _klInvitationTo(Object? a0) => todoMessage('cSideMenu.invitationTo', [a0]);

// ---- cSideMenu.manageGroup ----
// da (upstream, compiled): (name) => `Administrer ${name}`
// en (upstream, compiled): (name) => `Manage ${name}`
// kl (upstream, compiled): (name) => `Aqutsineq: ${name}`
String _daManageGroup(Object? a0) => todoMessage('cSideMenu.manageGroup', [a0]);
String _enManageGroup(Object? a0) => todoMessage('cSideMenu.manageGroup', [a0]);
String _klManageGroup(Object? a0) => todoMessage('cSideMenu.manageGroup', [a0]);

// ---- cSideMenu.manageGroupWaiting ----
// da (upstream, compiled): (name, n) => `Administrer ${name}, ${n} venter`
// en (upstream, compiled): (name, n) => `Manage ${name}, ${n} waiting`
// kl (upstream, compiled): (name, n) => `Aqutsineq: ${name} (${n})`
String _daManageGroupWaiting(Object? a0, Object? a1) => todoMessage('cSideMenu.manageGroupWaiting', [a0, a1]);
String _enManageGroupWaiting(Object? a0, Object? a1) => todoMessage('cSideMenu.manageGroupWaiting', [a0, a1]);
String _klManageGroupWaiting(Object? a0, Object? a1) => todoMessage('cSideMenu.manageGroupWaiting', [a0, a1]);

// ---- cSideMenu.unread ----
// da (upstream, compiled): (n) => `${n} ul\xE6ste`
// en (upstream, compiled): (n) => `${n} unread`
// kl (upstream, compiled): (n) => `Atuarneqanngitsut ${n}`
String _daUnread(Object? a0) => todoMessage('cSideMenu.unread', [a0]);
String _enUnread(Object? a0) => todoMessage('cSideMenu.unread', [a0]);
String _klUnread(Object? a0) => todoMessage('cSideMenu.unread', [a0]);

// ---- cSideMenu.moveGroup ----
// da (upstream, compiled): (name) => `Flyt ${name}`
// en (upstream, compiled): (name) => `Move ${name}`
// kl (upstream, compiled): (name) => `Nuuguk: ${name}`
String _daMoveGroup(Object? a0) => todoMessage('cSideMenu.moveGroup', [a0]);
String _enMoveGroup(Object? a0) => todoMessage('cSideMenu.moveGroup', [a0]);
String _klMoveGroup(Object? a0) => todoMessage('cSideMenu.moveGroup', [a0]);

// ---- cSideMenu.moved ----
// da (upstream, compiled): (name, place, of) => `${name} er flyttet til plads ${place} af ${of}`
// en (upstream, compiled): (name, place, of) => `${name} moved to place ${place} of ${of}`
// kl (upstream, compiled): (name, place, of) => `${name} nuunneqarpoq: ${place}/${of}`
String _daMoved(Object? a0, Object? a1, Object? a2) => todoMessage('cSideMenu.moved', [a0, a1, a2]);
String _enMoved(Object? a0, Object? a1, Object? a2) => todoMessage('cSideMenu.moved', [a0, a1, a2]);
String _klMoved(Object? a0, Object? a1, Object? a2) => todoMessage('cSideMenu.moved', [a0, a1, a2]);
