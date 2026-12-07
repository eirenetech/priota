// HAND-WRITTEN Dart ports of the function messages in cPolls.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_polls.dart';

typedef CPollsClosesAtFn = String Function(Object? a0);
typedef CPollsOptionFn = String Function(Object? a0);
typedef CPollsRemoveOptionFn = String Function(Object? a0);
typedef CPollsResultsShownOnCloseAtFn = String Function(Object? a0);
typedef CPollsVotesFn = String Function(Object? a0);
typedef CPollsClosesOnFn = String Function(Object? a0);

// ---- cPolls.closesAt ----
// da (upstream, compiled): (time) => `lukker ${time}`
// en (upstream, compiled): (time) => `closes ${time}`
// kl (upstream, compiled): (time) => `matussaaq ${time}`
String _daClosesAt(Object? a0) => todoMessage('cPolls.closesAt', [a0]);
String _enClosesAt(Object? a0) => todoMessage('cPolls.closesAt', [a0]);
String _klClosesAt(Object? a0) => todoMessage('cPolls.closesAt', [a0]);

// ---- cPolls.option ----
// da (upstream, compiled): (n) => `Valgmulighed ${n}`
// en (upstream, compiled): (n) => `Option ${n}`
// kl (upstream, compiled): (n) => `Toqqagassaq ${n}`
String _daOption(Object? a0) => todoMessage('cPolls.option', [a0]);
String _enOption(Object? a0) => todoMessage('cPolls.option', [a0]);
String _klOption(Object? a0) => todoMessage('cPolls.option', [a0]);

// ---- cPolls.removeOption ----
// da (upstream, compiled): (n) => `Fjern valgmulighed ${n}`
// en (upstream, compiled): (n) => `Remove option ${n}`
// kl (upstream, compiled): (n) => `Toqqagassaq ${n} peeruk`
String _daRemoveOption(Object? a0) => todoMessage('cPolls.removeOption', [a0]);
String _enRemoveOption(Object? a0) => todoMessage('cPolls.removeOption', [a0]);
String _klRemoveOption(Object? a0) => todoMessage('cPolls.removeOption', [a0]);

// ---- cPolls.resultsShownOnCloseAt ----
// da (upstream, compiled): (date) => `Resultatet vises, n\xE5r afstemningen lukker ${date}`
// en (upstream, compiled): (date) => `The result will be shown when the poll closes ${date}`
// kl (upstream, compiled): (date) => `Taasineq ${date} matuppat inernera takutinneqassaaq`
String _daResultsShownOnCloseAt(Object? a0) => todoMessage('cPolls.resultsShownOnCloseAt', [a0]);
String _enResultsShownOnCloseAt(Object? a0) => todoMessage('cPolls.resultsShownOnCloseAt', [a0]);
String _klResultsShownOnCloseAt(Object? a0) => todoMessage('cPolls.resultsShownOnCloseAt', [a0]);

// ---- cPolls.votes ----
// da (upstream, compiled): (n) => `${n} ${n === 1 ? "stemme" : "stemmer"}`
// en (upstream, compiled): (n) => n === 1 ? "1 vote" : `${n} votes`
// kl (upstream, compiled): (n) => n === 1 ? "taasineq 1" : `taasinerit ${n}`
String _daVotes(Object? a0) => todoMessage('cPolls.votes', [a0]);
String _enVotes(Object? a0) => todoMessage('cPolls.votes', [a0]);
String _klVotes(Object? a0) => todoMessage('cPolls.votes', [a0]);

// ---- cPolls.closesOn ----
// da (upstream, compiled): (date) => `Lukker ${date}`
// en (upstream, compiled): (date) => `Closes ${date}`
// kl (upstream, compiled): (date) => `${date} matussaaq`
String _daClosesOn(Object? a0) => todoMessage('cPolls.closesOn', [a0]);
String _enClosesOn(Object? a0) => todoMessage('cPolls.closesOn', [a0]);
String _klClosesOn(Object? a0) => todoMessage('cPolls.closesOn', [a0]);
