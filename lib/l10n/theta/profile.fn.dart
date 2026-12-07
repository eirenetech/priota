// HAND-WRITTEN Dart ports of the function messages in profile.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'profile.dart';

typedef ProfileMoreGroupsFn = String Function(num n);

// ---- profile.moreGroups ----
// da (upstream, compiled): (n) => `+${n} flere`
// en (upstream, compiled): (n) => `+${n} more`
// kl (upstream, compiled): (n) => `+${n} allat`
String _daMoreGroups(num n) => '+$n flere';
String _enMoreGroups(num n) => '+$n more';
String _klMoreGroups(num n) => '+$n allat';
