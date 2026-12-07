// HAND-WRITTEN Dart ports of the function messages in cGroupPicker.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_picker.dart';

typedef CGroupPickerRemoveFn = String Function(Object? a0);
typedef CGroupPickerMaxReachedFn = String Function(Object? a0);

// ---- cGroupPicker.remove ----
// da (upstream, compiled): (name) => `Fjern ${name}`
// en (upstream, compiled): (name) => `Remove ${name}`
// kl (upstream, compiled): (name) => `${name} peeruk`
String _daRemove(Object? a0) => todoMessage('cGroupPicker.remove', [a0]);
String _enRemove(Object? a0) => todoMessage('cGroupPicker.remove', [a0]);
String _klRemove(Object? a0) => todoMessage('cGroupPicker.remove', [a0]);

// ---- cGroupPicker.maxReached ----
// da (upstream, compiled): (max) => `Du kan h\xF8jst v\xE6lge ${max} grupper.`
// en (upstream, compiled): (max) => `You can choose at most ${max} groups.`
// kl (upstream, compiled): (max) => `Eqimattat annerpaamik ${max} toqqarsinnaavatit.`
String _daMaxReached(Object? a0) => todoMessage('cGroupPicker.maxReached', [a0]);
String _enMaxReached(Object? a0) => todoMessage('cGroupPicker.maxReached', [a0]);
String _klMaxReached(Object? a0) => todoMessage('cGroupPicker.maxReached', [a0]);
