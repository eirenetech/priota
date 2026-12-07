// HAND-WRITTEN Dart ports of the function messages in cFeedback.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_feedback.dart';

typedef CFeedbackRemovePhotoFn = String Function(num n);
typedef CFeedbackSendClientInfoFn = String Function(String info);

// ---- cFeedback.removePhoto ----
String _daRemovePhoto(num n) => 'Fjern billede $n';
String _enRemovePhoto(num n) => 'Remove photo $n';
String _klRemovePhoto(num n) => 'Asseq $n peeruk';

// ---- cFeedback.sendClientInfo ----
String _daSendClientInfo(String info) => 'Send teknisk info med: $info';
String _enSendClientInfo(String info) => 'Send technical info along: $info';
String _klSendClientInfo(String info) =>
    'Paasissutissat teknikkimut tunngasut ilanngullugit nassiukkit: $info';
