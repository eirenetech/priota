// HAND-WRITTEN Dart ports of the function messages in cLinkPreview.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_link_preview.dart';

typedef CLinkPreviewInvitedToFn = String Function(Object? a0);

// ---- cLinkPreview.invitedTo ----
// da (upstream, compiled): (group) => `Du er inviteret til ${group}`
// en (upstream, compiled): (group) => `You're invited to ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} qaaqquneqarputit`
String _daInvitedTo(Object? a0) => todoMessage('cLinkPreview.invitedTo', [a0]);
String _enInvitedTo(Object? a0) => todoMessage('cLinkPreview.invitedTo', [a0]);
String _klInvitedTo(Object? a0) => todoMessage('cLinkPreview.invitedTo', [a0]);
