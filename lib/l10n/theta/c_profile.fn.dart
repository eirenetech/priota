// HAND-WRITTEN Dart ports of the function messages in cProfile.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_profile.dart';

typedef CProfileProfileCardForFn = String Function(String name);
typedef CProfileMemberSinceFn = String Function(String date);
typedef CProfileGroupMemberSinceFn = String Function(String date);

// ---- cProfile.profileCardFor ----
String _daProfileCardFor(String name) => 'Profilkort for $name';
String _enProfileCardFor(String name) => 'Profile card for $name';
String _klProfileCardFor(String name) => 'Profilip allagartaa: $name';

// ---- cProfile.memberSince ----
String _daMemberSince(String date) => 'Medlem siden $date';
String _enMemberSince(String date) => 'Member since $date';
String _klMemberSince(String date) => 'Ilaasortaalerpoq $date';

// ---- cProfile.groupMemberSince ----
String _daGroupMemberSince(String date) => 'Medlem af gruppen siden $date';
String _enGroupMemberSince(String date) => 'Member of the group since $date';
String _klGroupMemberSince(String date) => 'Eqimattani ilaasortaalerpoq $date';
