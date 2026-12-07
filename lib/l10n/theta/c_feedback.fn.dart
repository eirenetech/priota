// HAND-WRITTEN Dart ports of the function messages in cFeedback.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_feedback.dart';

typedef CFeedbackRemovePhotoFn = String Function(Object? a0);
typedef CFeedbackSendClientInfoFn = String Function(Object? a0);

// ---- cFeedback.removePhoto ----
// da (upstream, compiled): (n) => `Fjern billede ${n}`
// en (upstream, compiled): (n) => `Remove photo ${n}`
// kl (upstream, compiled): (n) => `Asseq ${n} peeruk`
String _daRemovePhoto(Object? a0) => todoMessage('cFeedback.removePhoto', [a0]);
String _enRemovePhoto(Object? a0) => todoMessage('cFeedback.removePhoto', [a0]);
String _klRemovePhoto(Object? a0) => todoMessage('cFeedback.removePhoto', [a0]);

// ---- cFeedback.sendClientInfo ----
// da (upstream, compiled): (info) => `Send teknisk info med: ${info}`
// en (upstream, compiled): (info) => `Send technical info along: ${info}`
// kl (upstream, compiled): (info) => `Paasissutissat teknikkimut tunngasut ilanngullugit nassiukkit: ${info}`
String _daSendClientInfo(Object? a0) => todoMessage('cFeedback.sendClientInfo', [a0]);
String _enSendClientInfo(Object? a0) => todoMessage('cFeedback.sendClientInfo', [a0]);
String _klSendClientInfo(Object? a0) => todoMessage('cFeedback.sendClientInfo', [a0]);
