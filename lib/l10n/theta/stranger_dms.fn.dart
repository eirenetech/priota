// HAND-WRITTEN Dart ports of the function messages in strangerDms.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'stranger_dms.dart';

typedef StrangerDmsOnlySharedGroupsFn = String Function(String name);
typedef StrangerDmsOrganizerOfFn = String Function(String title);
typedef StrangerDmsAskedToJoinFn = String Function(String title);

// ---- strangerDms.onlySharedGroups ----
// da (upstream, compiled): (name) => `${name} modtager kun beskeder fra folk i f\xE6lles grupper.`
// en (upstream, compiled): (name) => `${name} only takes messages from people in a shared group.`
// kl (upstream, compiled): (name) => `${klCase(name, "-mi", "-imi")} taamaallaat tiguneqartarput eqimattanut ataatsimoorfiusunut ilaasut oqariartuutaat.`
String _daOnlySharedGroups(String name) =>
    '$name modtager kun beskeder fra folk i fælles grupper.';
String _enOnlySharedGroups(String name) =>
    '$name only takes messages from people in a shared group.';
String _klOnlySharedGroups(String name) =>
    '${klCase(name, '-mi', '-imi')} taamaallaat tiguneqartarput eqimattanut ataatsimoorfiusunut ilaasut oqariartuutaat.';

// ---- strangerDms.organizerOf ----
// da (upstream, compiled): (title) => `Arrang\xF8r af ${title}`
// en (upstream, compiled): (title) => `Organizer of ${title}`
// kl (upstream, compiled): (title) => `${klCase(title, "-mik", "-imik")} aaqqissuussisoq`
String _daOrganizerOf(String title) => 'Arrangør af $title';
String _enOrganizerOf(String title) => 'Organizer of $title';
String _klOrganizerOf(String title) =>
    '${klCase(title, '-mik', '-imik')} aaqqissuussisoq';

// ---- strangerDms.askedToJoin ----
// da (upstream, compiled): (title) => `Har anmodet om at deltage i ${title}`
// en (upstream, compiled): (title) => `Has asked to join ${title}`
// kl (upstream, compiled): (title) => `${klCase(title, "-mi", "-imi")} peqataaniarluni qinnuteqarsimavoq`
String _daAskedToJoin(String title) => 'Har anmodet om at deltage i $title';
String _enAskedToJoin(String title) => 'Has asked to join $title';
String _klAskedToJoin(String title) =>
    '${klCase(title, '-mi', '-imi')} peqataaniarluni qinnuteqarsimavoq';
