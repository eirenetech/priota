// HAND-WRITTEN Dart ports of the function messages in cGroupNotifications.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_notifications.dart';

typedef CGroupNotificationsFromTheGroupWithSummaryFn = String Function(
  String summary,
);

// ---- cGroupNotifications.fromTheGroupWithSummary ----
String _daFromTheGroupWithSummary(String summary) =>
    'Notifikationer fra gruppen: $summary';
String _enFromTheGroupWithSummary(String summary) =>
    'Notifications from the group: $summary';
String _klFromTheGroupWithSummary(String summary) =>
    'Eqimattanit nalunaarutit: $summary';
