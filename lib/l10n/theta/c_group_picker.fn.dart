// HAND-WRITTEN Dart ports of the function messages in cGroupPicker.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_picker.dart';

typedef CGroupPickerRemoveFn = String Function(String name);
typedef CGroupPickerMaxReachedFn = String Function(num max);

// ---- cGroupPicker.remove ----
String _daRemove(String name) => 'Fjern $name';
String _enRemove(String name) => 'Remove $name';
String _klRemove(String name) => '$name peeruk';

// ---- cGroupPicker.maxReached ----
String _daMaxReached(num max) => 'Du kan højst vælge $max grupper.';
String _enMaxReached(num max) => 'You can choose at most $max groups.';
String _klMaxReached(num max) =>
    'Eqimattat annerpaamik $max toqqarsinnaavatit.';
