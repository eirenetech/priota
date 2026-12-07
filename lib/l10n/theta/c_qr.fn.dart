// HAND-WRITTEN Dart ports of the function messages in cQr.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_qr.dart';

typedef CQrAltFn = String Function(Object? a0);

// ---- cQr.alt ----
// da (upstream, compiled): (name) => name ? `QR-kode til ${name}` : "QR-kode til invitationslinket"
// en (upstream, compiled): (name) => name ? `QR code for ${name}` : "QR code for the invitation link"
// kl (upstream, compiled): (name) => name ? `QR-kode til ${name}` : "QR-kode til invitationslinket"
String _daAlt(Object? a0) => todoMessage('cQr.alt', [a0]);
String _enAlt(Object? a0) => todoMessage('cQr.alt', [a0]);
String _klAlt(Object? a0) => todoMessage('cQr.alt', [a0]);
