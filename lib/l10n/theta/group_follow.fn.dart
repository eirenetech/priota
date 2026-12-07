// HAND-WRITTEN Dart ports of the function messages in groupFollow.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'group_follow.dart';

typedef GroupFollowFollowingGroupFn = String Function(String group);

// ---- groupFollow.followingGroup ----
// da (upstream, compiled): (group) => `${group}, f\xF8lger`
// en (upstream, compiled): (group) => `${group}, following`
// kl (upstream, compiled): (group) => `${group}, malinnaaffigisat`
String _daFollowingGroup(String group) => '$group, følger';
String _enFollowingGroup(String group) => '$group, following';
String _klFollowingGroup(String group) => '$group, malinnaaffigisat';
