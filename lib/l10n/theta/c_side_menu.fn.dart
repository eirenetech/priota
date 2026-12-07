// HAND-WRITTEN Dart ports of the function messages in cSideMenu.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_side_menu.dart';

typedef CSideMenuInvitationToFn = String Function(String name);
typedef CSideMenuManageGroupFn = String Function(String name);
typedef CSideMenuManageGroupWaitingFn = String Function(String name, num n);
typedef CSideMenuUnreadFn = String Function(num n);
typedef CSideMenuMoveGroupFn = String Function(String name);
typedef CSideMenuMovedFn = String Function(String name, num place, num of);

// ---- cSideMenu.invitationTo ----
String _daInvitationTo(String name) => 'Invitation til $name';
String _enInvitationTo(String name) => 'Invitation to $name';
String _klInvitationTo(String name) =>
    '${klCase(name, '-mut', '-imut')} qaaqqusissut';

// ---- cSideMenu.manageGroup ----
String _daManageGroup(String name) => 'Administrer $name';
String _enManageGroup(String name) => 'Manage $name';
String _klManageGroup(String name) => 'Aqutsineq: $name';

// ---- cSideMenu.manageGroupWaiting ----
String _daManageGroupWaiting(String name, num n) =>
    'Administrer $name, $n venter';
String _enManageGroupWaiting(String name, num n) => 'Manage $name, $n waiting';
String _klManageGroupWaiting(String name, num n) => 'Aqutsineq: $name ($n)';

// ---- cSideMenu.unread ----
String _daUnread(num n) => '$n ulæste';
String _enUnread(num n) => '$n unread';
String _klUnread(num n) => 'Atuarneqanngitsut $n';

// ---- cSideMenu.moveGroup ----
String _daMoveGroup(String name) => 'Flyt $name';
String _enMoveGroup(String name) => 'Move $name';
String _klMoveGroup(String name) => 'Nuuguk: $name';

// ---- cSideMenu.moved ----
String _daMoved(String name, num place, num of) =>
    '$name er flyttet til plads $place af $of';
String _enMoved(String name, num place, num of) =>
    '$name moved to place $place of $of';
String _klMoved(String name, num place, num of) =>
    '$name nuunneqarpoq: $place/$of';
