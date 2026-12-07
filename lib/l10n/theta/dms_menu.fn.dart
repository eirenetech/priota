// HAND-WRITTEN Dart ports of the function messages in dmsMenu.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms_menu.dart';

/// `lib/joinList.ts`: "Anna", "Anna og Bo", "Anna, Bo og Cecilie" (no serial comma).
String _joinList(List<String> items, String and) {
  if (items.length <= 1) return items.isEmpty ? '' : items[0];
  return '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';
}

typedef DmsMenuUnmuteUntilFn = String Function(String time, String? weekday);

/// [hours] is null for "until I turn it back on".
typedef DmsMenuMuteForFn = String Function(num? hours);
typedef DmsMenuRowActionsFn = String Function(String title);
typedef DmsMenuSelectAllFromFn = String Function(String group);
typedef DmsMenuAddSeesHistoryFn = String Function(List<String> names);
typedef DmsMenuAddAsRequestFn = String Function(List<String> names);
typedef DmsMenuBlockTitleFn = String Function(String? name);
typedef DmsMenuBlockBodyFn = String Function(String? name);

// ---- dmsMenu.unmuteUntil ----
// da (upstream, compiled): (time, weekday) => `Sl\xE5 lyd til (sl\xE5et fra til ${weekday ? `${weekday} ` : ""}${time})`
// en (upstream, compiled): (time, weekday) => `Unmute (muted until ${weekday ? `${weekday} ` : ""}${time})`
// kl (upstream, compiled): (time, weekday) => `Nipaa ikiguk (${weekday ? `${weekday} ` : ""}${time} tikillugu qaminngavoq)`
String _daUnmuteUntil(String time, String? weekday) =>
    'Slå lyd til (slået fra til ${weekday != null && weekday.isNotEmpty ? '$weekday ' : ''}$time)';
String _enUnmuteUntil(String time, String? weekday) =>
    'Unmute (muted until ${weekday != null && weekday.isNotEmpty ? '$weekday ' : ''}$time)';
String _klUnmuteUntil(String time, String? weekday) =>
    'Nipaa ikiguk (${weekday != null && weekday.isNotEmpty ? '$weekday ' : ''}$time tikillugu qaminngavoq)';

// ---- dmsMenu.muteFor ----
// da (upstream, compiled): (hours) => hours === null ? "Indtil jeg sl\xE5r den til" : hours === 1 ? "I 1 time" : `I ${hours} timer`
// en (upstream, compiled): (hours) => hours === null ? "Until I turn it back on" : hours === 1 ? "For 1 hour" : `For ${hours} hours`
// kl (upstream, compiled): (hours) => hours === null ? "Nammineq ikinnissaata tungaanut" : hours === 1 ? "Nalunaaquttap akunnerani ataatsimi" : `Nalunaaquttap akunnerini ${hours}-ni`
String _daMuteFor(num? hours) => hours == null
    ? 'Indtil jeg slår den til'
    : hours == 1
    ? 'I 1 time'
    : 'I $hours timer';
String _enMuteFor(num? hours) => hours == null
    ? 'Until I turn it back on'
    : hours == 1
    ? 'For 1 hour'
    : 'For $hours hours';
String _klMuteFor(num? hours) => hours == null
    ? 'Nammineq ikinnissaata tungaanut'
    : hours == 1
    ? 'Nalunaaquttap akunnerani ataatsimi'
    : 'Nalunaaquttap akunnerini $hours-ni';

// ---- dmsMenu.rowActions ----
// da (upstream, compiled): (title) => `Handlinger for samtalen: ${title}`
// en (upstream, compiled): (title) => `Actions for the conversation: ${title}`
// kl (upstream, compiled): (title) => `Oqaloqatigiinnermut iliuutsit: ${title}`
String _daRowActions(String title) => 'Handlinger for samtalen: $title';
String _enRowActions(String title) => 'Actions for the conversation: $title';
String _klRowActions(String title) => 'Oqaloqatigiinnermut iliuutsit: $title';

// ---- dmsMenu.selectAllFrom ----
// da (upstream, compiled): (group) => `V\xE6lg alle fra ${group}`
// en (upstream, compiled): (group) => `Select everyone from ${group}`
// kl (upstream, compiled): (group) => `${group}: ilaasortat tamaasa toqqakkit`
String _daSelectAllFrom(String group) => 'Vælg alle fra $group';
String _enSelectAllFrom(String group) => 'Select everyone from $group';
String _klSelectAllFrom(String group) => '$group: ilaasortat tamaasa toqqakkit';

// ---- dmsMenu.addSeesHistory ----
// da (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "og")} kan se alle tidligere beskeder i samtalen.`
// en (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "and")} can see every earlier message in the conversation.`
// kl (upstream, compiled): (names) => `${klCase((0, import_joinList.joinList)(names, "aamma"), "-mi", "-imi")} siornatigut oqariartuutit oqaloqatigiinnermiittut tamarmik takuneqarsinnaapput.`
String _daAddSeesHistory(List<String> names) =>
    '${_joinList(names, 'og')} kan se alle tidligere beskeder i samtalen.';
String _enAddSeesHistory(List<String> names) =>
    '${_joinList(names, 'and')} can see every earlier message in the conversation.';
String _klAddSeesHistory(List<String> names) =>
    '${klCase(_joinList(names, 'aamma'), '-mi', '-imi')} siornatigut oqariartuutit oqaloqatigiinnermiittut tamarmik takuneqarsinnaapput.';

// ---- dmsMenu.addAsRequest ----
// da (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "og")} f\xE5r samtalen som en anmodning, fordi I ikke har skrevet sammen f\xF8r.`
// en (upstream, compiled): (names) => `${(0, import_joinList.joinList)(names, "and")} ${names.length === 1 ? "gets" : "get"} the conversation as a request, because you haven't written together before.`
// kl (upstream, compiled): (names) => `${klCase((0, import_joinList.joinList)(names, "aamma"), "-p", "-ip")} oqaloqatigiinnersi qinnuteqaatitut paasissavaa, siornatigut allaffigeqatigiissimannginnassi.`
String _daAddAsRequest(List<String> names) =>
    '${_joinList(names, 'og')} får samtalen som en anmodning, fordi I ikke har skrevet sammen før.';
String _enAddAsRequest(List<String> names) =>
    "${_joinList(names, 'and')} ${names.length == 1 ? 'gets' : 'get'} the conversation as a request, because you haven't written together before.";
String _klAddAsRequest(List<String> names) =>
    '${klCase(_joinList(names, 'aamma'), '-p', '-ip')} oqaloqatigiinnersi qinnuteqaatitut paasissavaa, siornatigut allaffigeqatigiissimannginnassi.';

// ---- dmsMenu.blockTitle ----
// da (upstream, compiled): (name) => `Bloker ${name ?? "personen"}?`
// en (upstream, compiled): (name) => `Block ${name ?? "this person"}?`
// kl (upstream, compiled): (name) => `${name ?? "Inuk"} assersorniarpiuk?`
String _daBlockTitle(String? name) => 'Bloker ${name ?? 'personen'}?';
String _enBlockTitle(String? name) => 'Block ${name ?? 'this person'}?';
String _klBlockTitle(String? name) => '${name ?? 'Inuk'} assersorniarpiuk?';

// ---- dmsMenu.blockBody ----
// da (upstream, compiled): (name) => `${name ?? "personen"} kan ikke l\xE6ngere sende dig beskeder, og samtalen forsvinder fra din indbakke. Du kan fjerne blokeringen igen fra denne menu.`
// en (upstream, compiled): (name) => `${name ?? "This person"} can no longer send you messages, and the conversation disappears from your inbox. You can unblock them again from this menu.`
// kl (upstream, compiled): (name) => `${name ? klCase(name, "-p", "-ip") : "Inuup"} oqariartuutinik nassissinnaajunnaarpaatit oqaloqatigiinnerlu oqariartuutinit peerneqassaaq. Mattusimaneqarneq ugguuna iluarsisinnaavat.`
String _daBlockBody(String? name) =>
    '${name ?? 'personen'} kan ikke længere sende dig beskeder, og samtalen forsvinder fra din indbakke. Du kan fjerne blokeringen igen fra denne menu.';
String _enBlockBody(String? name) =>
    '${name ?? 'This person'} can no longer send you messages, and the conversation disappears from your inbox. You can unblock them again from this menu.';
String _klBlockBody(String? name) =>
    '${name != null && name.isNotEmpty ? klCase(name, '-p', '-ip') : 'Inuup'} oqariartuutinik nassissinnaajunnaarpaatit oqaloqatigiinnerlu oqariartuutinit peerneqassaaq. Mattusimaneqarneq ugguuna iluarsisinnaavat.';
