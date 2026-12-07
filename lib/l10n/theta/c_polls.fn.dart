// HAND-WRITTEN Dart ports of the function messages in cPolls.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_polls.dart';

typedef CPollsClosesAtFn = String Function(String time);
typedef CPollsOptionFn = String Function(num n);
typedef CPollsRemoveOptionFn = String Function(num n);
typedef CPollsResultsShownOnCloseAtFn = String Function(String date);
typedef CPollsVotesFn = String Function(num n);
typedef CPollsClosesOnFn = String Function(String date);

// ---- cPolls.closesAt ----
String _daClosesAt(String time) => 'lukker $time';
String _enClosesAt(String time) => 'closes $time';
String _klClosesAt(String time) => 'matussaaq $time';

// ---- cPolls.option ----
String _daOption(num n) => 'Valgmulighed $n';
String _enOption(num n) => 'Option $n';
String _klOption(num n) => 'Toqqagassaq $n';

// ---- cPolls.removeOption ----
String _daRemoveOption(num n) => 'Fjern valgmulighed $n';
String _enRemoveOption(num n) => 'Remove option $n';
String _klRemoveOption(num n) => 'Toqqagassaq $n peeruk';

// ---- cPolls.resultsShownOnCloseAt ----
String _daResultsShownOnCloseAt(String date) =>
    'Resultatet vises, når afstemningen lukker $date';
String _enResultsShownOnCloseAt(String date) =>
    'The result will be shown when the poll closes $date';
String _klResultsShownOnCloseAt(String date) =>
    'Taasineq $date matuppat inernera takutinneqassaaq';

// ---- cPolls.votes ----
String _daVotes(num n) => '$n ${n == 1 ? 'stemme' : 'stemmer'}';
String _enVotes(num n) => n == 1 ? '1 vote' : '$n votes';
String _klVotes(num n) => n == 1 ? 'taasineq 1' : 'taasinerit $n';

// ---- cPolls.closesOn ----
String _daClosesOn(String date) => 'Lukker $date';
String _enClosesOn(String date) => 'Closes $date';
String _klClosesOn(String date) => '$date matussaaq';
