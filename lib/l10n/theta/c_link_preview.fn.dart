// HAND-WRITTEN Dart ports of the function messages in cLinkPreview.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_link_preview.dart';

typedef CLinkPreviewInvitedToFn = String Function(String group);

// ---- cLinkPreview.invitedTo ----
String _daInvitedTo(String group) => 'Du er inviteret til $group';
String _enInvitedTo(String group) => "You're invited to $group";
String _klInvitedTo(String group) =>
    '${klCase(group, '-mut', '-imut')} qaaqquneqarputit';
