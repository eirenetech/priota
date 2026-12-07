// HAND-WRITTEN Dart ports of the function messages in cDataExport.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_data_export.dart';

typedef CDataExportReadyFn = String Function(Object? a0, Object? a1);
typedef CDataExportSizeMbFn = String Function(Object? a0);

// ---- cDataExport.ready ----
// da (upstream, compiled): (size, until) => `Din eksport er klar${size}. Den kan hentes indtil ${until}.`
// en (upstream, compiled): (size, until) => `Your export is ready${size}. You can download it until ${until}.`
// kl (upstream, compiled): (size, until) => `Zip-filit piareerpoq${size}. ${until} tikillugu aaneqarsinnaavoq.`
String _daReady(Object? a0, Object? a1) => todoMessage('cDataExport.ready', [a0, a1]);
String _enReady(Object? a0, Object? a1) => todoMessage('cDataExport.ready', [a0, a1]);
String _klReady(Object? a0, Object? a1) => todoMessage('cDataExport.ready', [a0, a1]);

// ---- cDataExport.sizeMb ----
// da (upstream, compiled): (mb) => ` (${mb} MB)`
// en (upstream, compiled): (mb) => ` (${mb} MB)`
// kl (upstream, compiled): (mb) => ` (${mb} MB)`
String _daSizeMb(Object? a0) => todoMessage('cDataExport.sizeMb', [a0]);
String _enSizeMb(Object? a0) => todoMessage('cDataExport.sizeMb', [a0]);
String _klSizeMb(Object? a0) => todoMessage('cDataExport.sizeMb', [a0]);
