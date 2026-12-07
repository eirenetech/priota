// HAND-WRITTEN Dart ports of the function messages in cDataExport.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_data_export.dart';

/// [size] is `sizeMb(...)` or empty.
typedef CDataExportReadyFn = String Function(String size, String until);
typedef CDataExportSizeMbFn = String Function(String mb);

// ---- cDataExport.ready ----
String _daReady(String size, String until) =>
    'Din eksport er klar$size. Den kan hentes indtil $until.';
String _enReady(String size, String until) =>
    'Your export is ready$size. You can download it until $until.';
String _klReady(String size, String until) =>
    'Zip-filit piareerpoq$size. $until tikillugu aaneqarsinnaavoq.';

// ---- cDataExport.sizeMb ----
String _daSizeMb(String mb) => ' ($mb MB)';
String _enSizeMb(String mb) => ' ($mb MB)';
String _klSizeMb(String mb) => ' ($mb MB)';
