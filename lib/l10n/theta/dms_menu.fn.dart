// HAND-WRITTEN Dart ports of the function messages in dmsMenu.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_menu.dart';

typedef DmsMenuUnmuteUntilFn = String Function(Object? a0, Object? a1);
typedef DmsMenuMuteForFn = String Function(Object? a0);
typedef DmsMenuRowActionsFn = String Function(Object? a0);
typedef DmsMenuSelectAllFromFn = String Function(Object? a0);
typedef DmsMenuAddSeesHistoryFn = String Function(Object? a0);
typedef DmsMenuAddAsRequestFn = String Function(Object? a0);
typedef DmsMenuBlockTitleFn = String Function(Object? a0);
typedef DmsMenuBlockBodyFn = String Function(Object? a0);

// ---- dmsMenu.unmuteUntil ----
// da (upstream, compiled): (time, weekday) => `Sl\xE5 lyd til (sl\xE5et fra til ${weekday ? `${weekday} ` : ""}${time})`
// en (upstream, compiled): (time, weekday) => `Unmute (muted until ${weekday ? `${weekday} ` : ""}${time})`
// kl (upstream, compiled): (time, weekday) => `Nipaa ikiguk (${weekday ? `${weekday} ` : ""}${time} tikillugu qaminngavoq)`
String _daUnmuteUntil(Object? a0, Object? a1) => todoMessage('dmsMenu.unmuteUntil', [a0, a1]);
String _enUnmuteUntil(Object? a0, Object? a1) => todoMessage('dmsMenu.unmuteUntil', [a0, a1]);
String _klUnmuteUntil(Object? a0, Object? a1) => todoMessage('dmsMenu.unmuteUntil', [a0, a1]);

// ---- dmsMenu.muteFor ----
// da (upstream, compiled): (hours) => hours === null ? "Indtil jeg sl\xE5r den til" : hours === 1 ? "I 1 time" : `I ${hours} timer`
// en (upstream, compiled): (hours) => hours === null ? "Until I turn it back on" : hours === 1 ? "For 1 hour" : `For ${hours} hours`
// kl (upstream, compiled): (hours) => hours === null ? "Nammineq ikinnissaata tungaanut" : hours === 1 ? "Nalunaaquttap akunnerani ataatsimi" : `Nalunaaquttap akunnerini ${hours}-ni`
String _daMuteFor(Object? a0) => todoMessage('dmsMenu.muteFor', [a0]);
String _enMuteFor(Object? a0) => todoMessage('dmsMenu.muteFor', [a0]);
String _klMuteFor(Object? a0) => todoMessage('dmsMenu.muteFor', [a0]);

// ---- dmsMenu.rowActions ----
// da (upstream, compiled): (title) => `Handlinger for samtalen: ${title}`
// en (upstream, compiled): (title) => `Actions for the conversation: ${title}`
// kl (upstream, compiled): (title) => `Oqaloqatigiinnermut iliuutsit: ${title}`
String _daRowActions(Object? a0) => todoMessage('dmsMenu.rowActions', [a0]);
String _enRowActions(Object? a0) => todoMessage('dmsMenu.rowActions', [a0]);
String _klRowActions(Object? a0) => todoMessage('dmsMenu.rowActions', [a0]);

// ---- dmsMenu.selectAllFrom ----
// da (upstream, compiled): (group) => `V\xE6lg alle fra ${group}`
// en (upstream, compiled): (group) => `Select everyone from ${group}`
// kl (upstream, compiled): (group) => `${group}: ilaasortat tamaasa toqqakkit`
String _daSelectAllFrom(Object? a0) => todoMessage('dmsMenu.selectAllFrom', [a0]);
String _enSelectAllFrom(Object? a0) => todoMessage('dmsMenu.selectAllFrom', [a0]);
String _klSelectAllFrom(Object? a0) => todoMessage('dmsMenu.selectAllFrom', [a0]);

// ---- dmsMenu.addSeesHistory ----
// da (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "og")} kan se alle tidligere beskeder i samtalen.`
// en (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "and")} can see every earlier message in the conversation.`
// kl (upstream, compiled): (names) => `${klCase((0, import_joinList.joinList)(names, "aamma"), "-mi", "-imi")} siornatigut oqariartuutit oqaloqatigiinnermiittut tamarmik takuneqarsinnaapput.`
String _daAddSeesHistory(Object? a0) => todoMessage('dmsMenu.addSeesHistory', [a0]);
String _enAddSeesHistory(Object? a0) => todoMessage('dmsMenu.addSeesHistory', [a0]);
String _klAddSeesHistory(Object? a0) => todoMessage('dmsMenu.addSeesHistory', [a0]);

// ---- dmsMenu.addAsRequest ----
// da (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "og")} f\xE5r samtalen som en anmodning, fordi I ikke har skrevet sammen f\xF8r.`
// en (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "and")} ${names.length === 1 ? "gets" : "get"} the conversation as a request, because you haven't written together before.`
// kl (upstream, compiled): (names) => `${klCase((0, import_joinList.joinList)(names, "aamma"), "-p", "-ip")} oqaloqatigiinnersi qinnuteqaatitut paasissavaa, siornatigut allaffigeqatigiissimannginnassi.`
String _daAddAsRequest(Object? a0) => todoMessage('dmsMenu.addAsRequest', [a0]);
String _enAddAsRequest(Object? a0) => todoMessage('dmsMenu.addAsRequest', [a0]);
String _klAddAsRequest(Object? a0) => todoMessage('dmsMenu.addAsRequest', [a0]);

// ---- dmsMenu.blockTitle ----
// da (upstream, compiled): (name) => `Bloker ${name ?? "personen"}?`
// en (upstream, compiled): (name) => `Block ${name ?? "this person"}?`
// kl (upstream, compiled): (name) => `${name ?? "Inuk"} assersorniarpiuk?`
String _daBlockTitle(Object? a0) => todoMessage('dmsMenu.blockTitle', [a0]);
String _enBlockTitle(Object? a0) => todoMessage('dmsMenu.blockTitle', [a0]);
String _klBlockTitle(Object? a0) => todoMessage('dmsMenu.blockTitle', [a0]);

// ---- dmsMenu.blockBody ----
// da (upstream, compiled): (name) => `${name ?? "personen"} kan ikke l\xE6ngere sende dig beskeder, og samtalen forsvinder fra din indbakke. Du kan fjerne blokeringen igen fra denne menu.`
// en (upstream, compiled): (name) => `${name ?? "This person"} can no longer send you messages, and the conversation disappears from your inbox. You can unblock them again from this menu.`
// kl (upstream, compiled): (name) => `${name ? klCase(name, "-p", "-ip") : "Inuup"} oqariartuutinik nassissinnaajunnaarpaatit oqaloqatigiinnerlu oqariartuutinit peerneqassaaq. Mattusimaneqarneq ugguuna iluarsisinnaavat.`
String _daBlockBody(Object? a0) => todoMessage('dmsMenu.blockBody', [a0]);
String _enBlockBody(Object? a0) => todoMessage('dmsMenu.blockBody', [a0]);
String _klBlockBody(Object? a0) => todoMessage('dmsMenu.blockBody', [a0]);
