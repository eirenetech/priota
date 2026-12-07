// HAND-WRITTEN Dart ports of the function messages in strangerDms.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'stranger_dms.dart';

typedef StrangerDmsOnlySharedGroupsFn = String Function(Object? a0);
typedef StrangerDmsOrganizerOfFn = String Function(Object? a0);
typedef StrangerDmsAskedToJoinFn = String Function(Object? a0);

// ---- strangerDms.onlySharedGroups ----
// da (upstream, compiled): (name) => `${name} modtager kun beskeder fra folk i f\xE6lles grupper.`
// en (upstream, compiled): (name) => `${name} only takes messages from people in a shared group.`
// kl (upstream, compiled): (name) => `${klCase(name, "-mi", "-imi")} taamaallaat tiguneqartarput eqimattanut ataatsimoorfiusunut ilaasut oqariartuutaat.`
String _daOnlySharedGroups(Object? a0) => todoMessage('strangerDms.onlySharedGroups', [a0]);
String _enOnlySharedGroups(Object? a0) => todoMessage('strangerDms.onlySharedGroups', [a0]);
String _klOnlySharedGroups(Object? a0) => todoMessage('strangerDms.onlySharedGroups', [a0]);

// ---- strangerDms.organizerOf ----
// da (upstream, compiled): (title) => `Arrang\xF8r af ${title}`
// en (upstream, compiled): (title) => `Organizer of ${title}`
// kl (upstream, compiled): (title) => `${klCase(title, "-mik", "-imik")} aaqqissuussisoq`
String _daOrganizerOf(Object? a0) => todoMessage('strangerDms.organizerOf', [a0]);
String _enOrganizerOf(Object? a0) => todoMessage('strangerDms.organizerOf', [a0]);
String _klOrganizerOf(Object? a0) => todoMessage('strangerDms.organizerOf', [a0]);

// ---- strangerDms.askedToJoin ----
// da (upstream, compiled): (title) => `Har anmodet om at deltage i ${title}`
// en (upstream, compiled): (title) => `Has asked to join ${title}`
// kl (upstream, compiled): (title) => `${klCase(title, "-mi", "-imi")} peqataaniarluni qinnuteqarsimavoq`
String _daAskedToJoin(Object? a0) => todoMessage('strangerDms.askedToJoin', [a0]);
String _enAskedToJoin(Object? a0) => todoMessage('strangerDms.askedToJoin', [a0]);
String _klAskedToJoin(Object? a0) => todoMessage('strangerDms.askedToJoin', [a0]);
