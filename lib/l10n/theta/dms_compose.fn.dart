// HAND-WRITTEN Dart ports of the function messages in dmsCompose.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_compose.dart';

typedef DmsComposeCantWriteToFn = String Function(Object? a0);
typedef DmsComposeRequestNoticeFn = String Function(Object? a0);
typedef DmsComposeGroupRequestNoticeFn = String Function(Object? a0);
typedef DmsComposeRemovePersonFn = String Function(Object? a0);
typedef DmsComposeSharedGroupsFn = String Function(Object? a0);
typedef DmsComposeSearchFailedFn = String Function(Object? a0);
typedef DmsComposeGroupMembersFn = String Function(Object? a0);
typedef DmsComposePostParticipantsFn = String Function(Object? a0);

// ---- dmsCompose.cantWriteTo ----
// da (upstream, compiled): (name) => `Du kan ikke skrive til ${name}`
// en (upstream, compiled): (name) => `You can't write to ${name}`
// kl (upstream, compiled): (name) => `${name} allaffigisinnaanngilat`
String _daCantWriteTo(Object? a0) => todoMessage('dmsCompose.cantWriteTo', [a0]);
String _enCantWriteTo(Object? a0) => todoMessage('dmsCompose.cantWriteTo', [a0]);
String _klCantWriteTo(Object? a0) => todoMessage('dmsCompose.cantWriteTo', [a0]);

// ---- dmsCompose.requestNotice ----
// da (upstream, compiled): (name) => `Din f\xF8rste besked er en anmodning. ${name} skal sige ja, f\xF8r I kan skrive videre.`
// en (upstream, compiled): (name) => `Your first message is a request. ${name} has to say yes before you can carry on.`
// kl (upstream, compiled): (name) => `Oqariartuutit siulleq qinnuteqaataavoq. ${name} akuersereerpat aatsaat allaffigeqatigiinnersi nangissinnaavarsi.`
String _daRequestNotice(Object? a0) => todoMessage('dmsCompose.requestNotice', [a0]);
String _enRequestNotice(Object? a0) => todoMessage('dmsCompose.requestNotice', [a0]);
String _klRequestNotice(Object? a0) => todoMessage('dmsCompose.requestNotice', [a0]);

// ---- dmsCompose.groupRequestNotice ----
// da (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "og")} f\xE5r beskeden som en anmodning, fordi I ikke har skrevet sammen f\xF8r.`
// en (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "and")} ${names.length === 1 ? "gets" : "get"} the message as a request, because you haven't written together before.`
// kl (upstream, compiled): (names) => `Oqariartuut ${klCase((0, import_joinList.joinList)(names, "aamma"), "-mi", "-imi")} qinnuteqaatitut tiguneqarpoq, siornatigut allaqatigiissimannginnersi pissutigalugu.`
String _daGroupRequestNotice(Object? a0) => todoMessage('dmsCompose.groupRequestNotice', [a0]);
String _enGroupRequestNotice(Object? a0) => todoMessage('dmsCompose.groupRequestNotice', [a0]);
String _klGroupRequestNotice(Object? a0) => todoMessage('dmsCompose.groupRequestNotice', [a0]);

// ---- dmsCompose.removePerson ----
// da (upstream, compiled): (name) => `Fjern ${name}`
// en (upstream, compiled): (name) => `Remove ${name}`
// kl (upstream, compiled): (name) => `${name} peeruk`
String _daRemovePerson(Object? a0) => todoMessage('dmsCompose.removePerson', [a0]);
String _enRemovePerson(Object? a0) => todoMessage('dmsCompose.removePerson', [a0]);
String _klRemovePerson(Object? a0) => todoMessage('dmsCompose.removePerson', [a0]);

// ---- dmsCompose.sharedGroups ----
// da (upstream, compiled): (names) => `F\xE6lles: ${names.join(", ")}`
// en (upstream, compiled): (names) => `In common: ${names.join(", ")}`
// kl (upstream, compiled): (names) => `Ataatsimoorfigisat: ${names.join(", ")}`
String _daSharedGroups(Object? a0) => todoMessage('dmsCompose.sharedGroups', [a0]);
String _enSharedGroups(Object? a0) => todoMessage('dmsCompose.sharedGroups', [a0]);
String _klSharedGroups(Object? a0) => todoMessage('dmsCompose.sharedGroups', [a0]);

// ---- dmsCompose.searchFailed ----
// da (upstream, compiled): (why) => ({ offline: "Ingen internetforbindelse", theta: "Der er en fejl p\xE5 Theta, beklager. Pr\xF8v venligst igen senere.", noAccess: "Du har ikke l\xE6ngere adgang til gruppen.", signedOut: "Du er logget ud af Theta" })[why]
// en (upstream, compiled): (why) => ({ offline: "No internet connection", theta: "Something went wrong on Theta, sorry. Please try again later.", noAccess: "You no longer have access to the group.", signedOut: "You're signed out of Theta" })[why]
// kl (upstream, compiled): (why) => ({ offline: "Internettimut attaveqanngilaq", theta: "Kukkuneq Thetameersuuvoq ajuusaarutigaarpullu. Kingusinnerusukkut misileeqqikkina.", noAccess: "Eqimattamut isersinnaajunnaarputit.", signedOut: "Theta-mit anivutit" })[why]
String _daSearchFailed(Object? a0) => todoMessage('dmsCompose.searchFailed', [a0]);
String _enSearchFailed(Object? a0) => todoMessage('dmsCompose.searchFailed', [a0]);
String _klSearchFailed(Object? a0) => todoMessage('dmsCompose.searchFailed', [a0]);

// ---- dmsCompose.groupMembers ----
// da (upstream, compiled): (group) => `Medlemmer af ${group}`
// en (upstream, compiled): (group) => `Members of ${group}`
// kl (upstream, compiled): (group) => `Eqimattap ilaasortai: ${group}`
String _daGroupMembers(Object? a0) => todoMessage('dmsCompose.groupMembers', [a0]);
String _enGroupMembers(Object? a0) => todoMessage('dmsCompose.groupMembers', [a0]);
String _klGroupMembers(Object? a0) => todoMessage('dmsCompose.groupMembers', [a0]);

// ---- dmsCompose.postParticipants ----
// da (upstream, compiled): (leftOut) => leftOut > 0 ? `Opslagets forfatter og dem, der har kommenteret \u2014 de f\xF8rste 99. ${leftOut} mere fik ikke plads, for en samtale kan h\xF8jst have 100 deltagere.` : "Opslagets forfatter og dem, der har kommenteret."
// en (upstream, compiled): (leftOut) => leftOut > 0 ? `The post's author and everyone who commented \u2014 the first 99. ${leftOut} more didn't fit, as a conversation can have at most 100 participants.` : "The post's author and everyone who commented."
// kl (upstream, compiled): (leftOut) => leftOut > 0 ? `Allagarsiussap allattua oqaaseqarsimasullu \u2014 siulliit 99. ${leftOut} ilanngunneqarsinnaanngillat, oqaloqatigiinnermi peqataasut 100-t sinnersinnaanngimmata.` : "Allagarsiussap allattua oqaaseqarsimasullu."
String _daPostParticipants(Object? a0) => todoMessage('dmsCompose.postParticipants', [a0]);
String _enPostParticipants(Object? a0) => todoMessage('dmsCompose.postParticipants', [a0]);
String _klPostParticipants(Object? a0) => todoMessage('dmsCompose.postParticipants', [a0]);
