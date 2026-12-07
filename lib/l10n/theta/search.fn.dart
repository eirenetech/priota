// HAND-WRITTEN Dart ports of the function messages in search.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'search.dart';

typedef SearchNoResultsFn = String Function(String query);
typedef SearchResultCountFn = String Function(num n);
typedef SearchScopedToFn = String Function(String group);
typedef SearchRemoveScopeFn = String Function(String group);

// ---- search.noResults ----
// da (upstream, compiled): (query) => `Ingen resultater for \u201C${query}\u201D`
// en (upstream, compiled): (query) => `No results for \u201C${query}\u201D`
// kl (upstream, compiled): (query) => `\u201C${query}\u201D ujarlerfigalugu nassaartoqanngilaq`
String _daNoResults(String query) => 'Ingen resultater for “$query”';
String _enNoResults(String query) => 'No results for “$query”';
String _klNoResults(String query) =>
    '“$query” ujarlerfigalugu nassaartoqanngilaq';

// ---- search.resultCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 resultat" : `${n} resultater`
// en (upstream, compiled): (n) => n === 1 ? "1 result" : `${n} results`
// kl (upstream, compiled): (n) => n === 1 ? "inerneq 1" : `inernerit ${n}`
String _daResultCount(num n) => n == 1 ? '1 resultat' : '$n resultater';
String _enResultCount(num n) => n == 1 ? '1 result' : '$n results';
String _klResultCount(num n) => n == 1 ? 'inerneq 1' : 'inernerit $n';

// ---- search.scopedTo ----
// da (upstream, compiled): (group) => `S\xF8g i ${group}`
// en (upstream, compiled): (group) => `Search in ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mi", "-imi")} ujarlerit`
String _daScopedTo(String group) => 'Søg i $group';
String _enScopedTo(String group) => 'Search in $group';
String _klScopedTo(String group) => '${klCase(group, '-mi', '-imi')} ujarlerit';

// ---- search.removeScope ----
// da (upstream, compiled): (group) => `Fjern afgr\xE6nsningen til ${group}`
// en (upstream, compiled): (group) => `Stop searching only in ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} killilersuineq peeruk`
String _daRemoveScope(String group) => 'Fjern afgrænsningen til $group';
String _enRemoveScope(String group) => 'Stop searching only in $group';
String _klRemoveScope(String group) =>
    '${klCase(group, '-mut', '-imut')} killilersuineq peeruk';
