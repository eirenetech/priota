// HAND-WRITTEN Dart ports of the function messages in search.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'search.dart';

typedef SearchNoResultsFn = String Function(Object? a0);
typedef SearchResultCountFn = String Function(Object? a0);
typedef SearchScopedToFn = String Function(Object? a0);
typedef SearchRemoveScopeFn = String Function(Object? a0);

// ---- search.noResults ----
// da (upstream, compiled): (query) => `Ingen resultater for \u201C${query}\u201D`
// en (upstream, compiled): (query) => `No results for \u201C${query}\u201D`
// kl (upstream, compiled): (query) => `\u201C${query}\u201D ujarlerfigalugu nassaartoqanngilaq`
String _daNoResults(Object? a0) => todoMessage('search.noResults', [a0]);
String _enNoResults(Object? a0) => todoMessage('search.noResults', [a0]);
String _klNoResults(Object? a0) => todoMessage('search.noResults', [a0]);

// ---- search.resultCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 resultat" : `${n} resultater`
// en (upstream, compiled): (n) => n === 1 ? "1 result" : `${n} results`
// kl (upstream, compiled): (n) => n === 1 ? "inerneq 1" : `inernerit ${n}`
String _daResultCount(Object? a0) => todoMessage('search.resultCount', [a0]);
String _enResultCount(Object? a0) => todoMessage('search.resultCount', [a0]);
String _klResultCount(Object? a0) => todoMessage('search.resultCount', [a0]);

// ---- search.scopedTo ----
// da (upstream, compiled): (group) => `S\xF8g i ${group}`
// en (upstream, compiled): (group) => `Search in ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mi", "-imi")} ujarlerit`
String _daScopedTo(Object? a0) => todoMessage('search.scopedTo', [a0]);
String _enScopedTo(Object? a0) => todoMessage('search.scopedTo', [a0]);
String _klScopedTo(Object? a0) => todoMessage('search.scopedTo', [a0]);

// ---- search.removeScope ----
// da (upstream, compiled): (group) => `Fjern afgr\xE6nsningen til ${group}`
// en (upstream, compiled): (group) => `Stop searching only in ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} killilersuineq peeruk`
String _daRemoveScope(Object? a0) => todoMessage('search.removeScope', [a0]);
String _enRemoveScope(Object? a0) => todoMessage('search.removeScope', [a0]);
String _klRemoveScope(Object? a0) => todoMessage('search.removeScope', [a0]);
