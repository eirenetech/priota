// HAND-WRITTEN Dart ports of the function messages in cFiles.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_files.dart';

typedef CFilesOpenFn = String Function(Object? a0);

// ---- cFiles.open ----
// da (upstream, compiled): (name) => `\xC5bn ${name}`
// en (upstream, compiled): (name) => `Open ${name}`
// kl (upstream, compiled): (name) => `${name} ammaruk`
String _daOpen(Object? a0) => todoMessage('cFiles.open', [a0]);
String _enOpen(Object? a0) => todoMessage('cFiles.open', [a0]);
String _klOpen(Object? a0) => todoMessage('cFiles.open', [a0]);
