// HAND-WRITTEN Dart ports of the function messages in dmsCompose.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_compose.dart';

/// `lib/joinList.ts`: "Anna", "Anna og Bo", "Anna, Bo og Cecilie" (no serial comma).
String _joinList(List<String> items, String and) {
  if (items.length <= 1) return items.isEmpty ? '' : items[0];
  return '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';
}

typedef DmsComposeCantWriteToFn = String Function(String name);
typedef DmsComposeRequestNoticeFn = String Function(String name);
typedef DmsComposeGroupRequestNoticeFn = String Function(List<String> names);
typedef DmsComposeRemovePersonFn = String Function(String name);
typedef DmsComposeSharedGroupsFn = String Function(List<String> names);

/// [why] is a `SearchFailure`: `offline`, `theta`, `noAccess` or `signedOut`.
typedef DmsComposeSearchFailedFn = String Function(String why);
typedef DmsComposeGroupMembersFn = String Function(String group);
typedef DmsComposePostParticipantsFn = String Function(num leftOut);

// ---- dmsCompose.cantWriteTo ----
// da (upstream, compiled): (name) => `Du kan ikke skrive til ${name}`
// en (upstream, compiled): (name) => `You can't write to ${name}`
// kl (upstream, compiled): (name) => `${name} allaffigisinnaanngilat`
String _daCantWriteTo(String name) => 'Du kan ikke skrive til $name';
String _enCantWriteTo(String name) => "You can't write to $name";
String _klCantWriteTo(String name) => '$name allaffigisinnaanngilat';

// ---- dmsCompose.requestNotice ----
// da (upstream, compiled): (name) => `Din f\xF8rste besked er en anmodning. ${name} skal sige ja, f\xF8r I kan skrive videre.`
// en (upstream, compiled): (name) => `Your first message is a request. ${name} has to say yes before you can carry on.`
// kl (upstream, compiled): (name) => `Oqariartuutit siulleq qinnuteqaataavoq. ${name} akuersereerpat aatsaat allaffigeqatigiinnersi nangissinnaavarsi.`
String _daRequestNotice(String name) =>
    'Din første besked er en anmodning. $name skal sige ja, før I kan skrive videre.';
String _enRequestNotice(String name) =>
    'Your first message is a request. $name has to say yes before you can carry on.';
String _klRequestNotice(String name) =>
    'Oqariartuutit siulleq qinnuteqaataavoq. $name akuersereerpat aatsaat allaffigeqatigiinnersi nangissinnaavarsi.';

// ---- dmsCompose.groupRequestNotice ----
// da (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "og")} f\xE5r beskeden som en anmodning, fordi I ikke har skrevet sammen f\xF8r.`
// en (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "and")} ${names.length === 1 ? "gets" : "get"} the message as a request, because you haven't written together before.`
// kl (upstream, compiled): (names) => `Oqariartuut ${klCase((0, import_joinList.joinList)(names, "aamma"), "-mi", "-imi")} qinnuteqaatitut tiguneqarpoq, siornatigut allaqatigiissimannginnersi pissutigalugu.`
String _daGroupRequestNotice(List<String> names) =>
    '${_joinList(names, 'og')} får beskeden som en anmodning, fordi I ikke har skrevet sammen før.';
String _enGroupRequestNotice(List<String> names) =>
    "${_joinList(names, 'and')} ${names.length == 1 ? 'gets' : 'get'} the message as a request, because you haven't written together before.";
String _klGroupRequestNotice(List<String> names) =>
    'Oqariartuut ${klCase(_joinList(names, 'aamma'), '-mi', '-imi')} qinnuteqaatitut tiguneqarpoq, siornatigut allaqatigiissimannginnersi pissutigalugu.';

// ---- dmsCompose.removePerson ----
// da (upstream, compiled): (name) => `Fjern ${name}`
// en (upstream, compiled): (name) => `Remove ${name}`
// kl (upstream, compiled): (name) => `${name} peeruk`
String _daRemovePerson(String name) => 'Fjern $name';
String _enRemovePerson(String name) => 'Remove $name';
String _klRemovePerson(String name) => '$name peeruk';

// ---- dmsCompose.sharedGroups ----
// da (upstream, compiled): (names) => `F\xE6lles: ${names.join(", ")}`
// en (upstream, compiled): (names) => `In common: ${names.join(", ")}`
// kl (upstream, compiled): (names) => `Ataatsimoorfigisat: ${names.join(", ")}`
String _daSharedGroups(List<String> names) => 'Fælles: ${names.join(', ')}';
String _enSharedGroups(List<String> names) => 'In common: ${names.join(', ')}';
String _klSharedGroups(List<String> names) =>
    'Ataatsimoorfigisat: ${names.join(', ')}';

// ---- dmsCompose.searchFailed ----
// da (upstream, compiled): (why) => ({ offline: "Ingen internetforbindelse", theta: "Der er en fejl p\xE5 Theta, beklager. Pr\xF8v venligst igen senere.", noAccess: "Du har ikke l\xE6ngere adgang til gruppen.", signedOut: "Du er logget ud af Theta" })[why]
// en (upstream, compiled): (why) => ({ offline: "No internet connection", theta: "Something went wrong on Theta, sorry. Please try again later.", noAccess: "You no longer have access to the group.", signedOut: "You're signed out of Theta" })[why]
// kl (upstream, compiled): (why) => ({ offline: "Internettimut attaveqanngilaq", theta: "Kukkuneq Thetameersuuvoq ajuusaarutigaarpullu. Kingusinnerusukkut misileeqqikkina.", noAccess: "Eqimattamut isersinnaajunnaarputit.", signedOut: "Theta-mit anivutit" })[why]
String _daSearchFailed(String why) => switch (why) {
  'offline' => 'Ingen internetforbindelse',
  'theta' => 'Der er en fejl på Theta, beklager. Prøv venligst igen senere.',
  'noAccess' => 'Du har ikke længere adgang til gruppen.',
  'signedOut' => 'Du er logget ud af Theta',
  _ => why,
};
String _enSearchFailed(String why) => switch (why) {
  'offline' => 'No internet connection',
  'theta' => 'Something went wrong on Theta, sorry. Please try again later.',
  'noAccess' => 'You no longer have access to the group.',
  'signedOut' => "You're signed out of Theta",
  _ => why,
};
String _klSearchFailed(String why) => switch (why) {
  'offline' => 'Internettimut attaveqanngilaq',
  'theta' =>
    'Kukkuneq Thetameersuuvoq ajuusaarutigaarpullu. Kingusinnerusukkut misileeqqikkina.',
  'noAccess' => 'Eqimattamut isersinnaajunnaarputit.',
  'signedOut' => 'Theta-mit anivutit',
  _ => why,
};

// ---- dmsCompose.groupMembers ----
// da (upstream, compiled): (group) => `Medlemmer af ${group}`
// en (upstream, compiled): (group) => `Members of ${group}`
// kl (upstream, compiled): (group) => `Eqimattap ilaasortai: ${group}`
String _daGroupMembers(String group) => 'Medlemmer af $group';
String _enGroupMembers(String group) => 'Members of $group';
String _klGroupMembers(String group) => 'Eqimattap ilaasortai: $group';

// ---- dmsCompose.postParticipants ----
// da (upstream, compiled): (leftOut) => leftOut > 0 ? `Opslagets forfatter og dem, der har kommenteret \u2014 de f\xF8rste 99. ${leftOut} mere fik ikke plads, for en samtale kan h\xF8jst have 100 deltagere.` : "Opslagets forfatter og dem, der har kommenteret."
// en (upstream, compiled): (leftOut) => leftOut > 0 ? `The post's author and everyone who commented \u2014 the first 99. ${leftOut} more didn't fit, as a conversation can have at most 100 participants.` : "The post's author and everyone who commented."
// kl (upstream, compiled): (leftOut) => leftOut > 0 ? `Allagarsiussap allattua oqaaseqarsimasullu \u2014 siulliit 99. ${leftOut} ilanngunneqarsinnaanngillat, oqaloqatigiinnermi peqataasut 100-t sinnersinnaanngimmata.` : "Allagarsiussap allattua oqaaseqarsimasullu."
String _daPostParticipants(num leftOut) => leftOut > 0
    ? 'Opslagets forfatter og dem, der har kommenteret — de første 99. $leftOut mere fik ikke plads, for en samtale kan højst have 100 deltagere.'
    : 'Opslagets forfatter og dem, der har kommenteret.';
String _enPostParticipants(num leftOut) => leftOut > 0
    ? "The post's author and everyone who commented — the first 99. $leftOut more didn't fit, as a conversation can have at most 100 participants."
    : "The post's author and everyone who commented.";
String _klPostParticipants(num leftOut) => leftOut > 0
    ? 'Allagarsiussap allattua oqaaseqarsimasullu — siulliit 99. $leftOut ilanngunneqarsinnaanngillat, oqaloqatigiinnermi peqataasut 100-t sinnersinnaanngimmata.'
    : 'Allagarsiussap allattua oqaaseqarsimasullu.';
