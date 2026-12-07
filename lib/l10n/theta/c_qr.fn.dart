// HAND-WRITTEN Dart ports of the function messages in cQr.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_qr.dart';

/// [name] may be empty: then the alt text names the invitation link.
typedef CQrAltFn = String Function(String name);

// ---- cQr.alt ----
String _daAlt(String name) =>
    name.isNotEmpty ? 'QR-kode til $name' : 'QR-kode til invitationslinket';
String _enAlt(String name) =>
    name.isNotEmpty ? 'QR code for $name' : 'QR code for the invitation link';
String _klAlt(String name) =>
    name.isNotEmpty ? 'QR-kode: $name' : 'Qaaqqusissummut linkimut QR-kode';
