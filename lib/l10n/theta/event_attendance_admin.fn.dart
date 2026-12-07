// HAND-WRITTEN Dart ports of the function messages in eventAttendanceAdmin.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_attendance_admin.dart';

typedef EventAttendanceAdminPreviewFn = String Function(
  num valid,
  num invalid,
  num duplicates,
);
typedef EventAttendanceAdminLineNFn = String Function(num n);
typedef EventAttendanceAdminGoToLineFn = String Function(num n);
typedef EventAttendanceAdminAlsoOnLineFn = String Function(num n);
typedef EventAttendanceAdminTooManyFn = String Function(String max);
typedef EventAttendanceAdminDiffFn = String Function(num added, num removed);
typedef EventAttendanceAdminAddedListFn = String Function(num n);
typedef EventAttendanceAdminRemovedListFn = String Function(num n);
typedef EventAttendanceAdminSavedListFn = String Function(
  num added,
  num removed,
  num autoApproved,
);
typedef EventAttendanceAdminAttendingOfFn = String Function(
  String attending,
  String total,
);
typedef EventAttendanceAdminRestCountsFn = String Function(
  String declined,
  String notResponded,
);
typedef EventAttendanceAdminShowMoreInviteesFn = String Function(String n);
typedef EventAttendanceAdminInviteOffBodyFn = String Function(num n);
typedef EventAttendanceAdminRequestsToJoinTabFn = String Function(num n);
typedef EventAttendanceAdminApproveOneFn = String Function(String name);
typedef EventAttendanceAdminDeclineOneFn = String Function(String name);
typedef EventAttendanceAdminApproveAnywayOneFn = String Function(String name);
typedef EventAttendanceAdminSelectFn = String Function(String name);
typedef EventAttendanceAdminApproveSelectedFn = String Function(num n);
typedef EventAttendanceAdminDeclineSelectedFn = String Function(num n);
typedef EventAttendanceAdminRequestedAtFn = String Function(String when);
typedef EventAttendanceAdminDeclinedAtFn = String Function(String when);
typedef EventAttendanceAdminWriteToFn = String Function(String name);
typedef EventAttendanceAdminMoreSharedGroupsFn = String Function(num n);
typedef EventAttendanceAdminApprovedNFn = String Function(num n);
typedef EventAttendanceAdminDeclinedNFn = String Function(num n);
typedef EventAttendanceAdminDeclineTitleFn = String Function(num n);
typedef EventAttendanceAdminCharCountFn = String Function(num n, num max);
typedef EventAttendanceAdminRemoveAttendeeFn = String Function(String name);
typedef EventAttendanceAdminRemoveTitleFn = String Function(String name);

// ---- eventAttendanceAdmin.preview ----
// da (upstream, compiled): (valid, invalid, duplicates) => `${valid} ${valid === 1 ? "gyldig" : "gyldige"}, ${invalid} ${invalid === 1 ? "ugyldig" : "ugyldige"}, ${duplicates} ${duplicates === 1 ? "dublet" : "dubletter"}`
// en (upstream, compiled): (valid, invalid, duplicates) => `${valid} valid, ${invalid} invalid, ${duplicates} ${duplicates === 1 ? "duplicate" : "duplicates"}`
// kl (upstream, compiled): (valid, invalid, duplicates) => `${valid} ${valid === 1 ? "gyldig" : "gyldige"}, ${invalid} ${invalid === 1 ? "ugyldig" : "ugyldige"}, ${duplicates} ${duplicates === 1 ? "dublet" : "dubletter"}`
String _daPreview(num valid, num invalid, num duplicates) =>
    "$valid ${valid == 1 ? "gyldig" : "gyldige"}, $invalid ${invalid == 1 ? "ugyldig" : "ugyldige"}, $duplicates ${duplicates == 1 ? "dublet" : "dubletter"}";
String _enPreview(num valid, num invalid, num duplicates) =>
    "$valid valid, $invalid invalid, $duplicates ${duplicates == 1 ? "duplicate" : "duplicates"}";
String _klPreview(num valid, num invalid, num duplicates) =>
    "$valid atorsinnaasut, $invalid atorsinnaanngitsut, $duplicates marloriaammik allatat";

// ---- eventAttendanceAdmin.lineN ----
// da (upstream, compiled): (n) => `Linje ${n}`
// en (upstream, compiled): (n) => `Line ${n}`
// kl (upstream, compiled): (n) => `Linje ${n}`
String _daLineN(num n) => "Linje $n";
String _enLineN(num n) => "Line $n";
String _klLineN(num n) => "Titarneq $n";

// ---- eventAttendanceAdmin.goToLine ----
// da (upstream, compiled): (n) => `G\xE5 til linje ${n}`
// en (upstream, compiled): (n) => `Go to line ${n}`
// kl (upstream, compiled): (n) => `G\xE5 til linje ${n}`
String _daGoToLine(num n) => "Gå til linje $n";
String _enGoToLine(num n) => "Go to line $n";
String _klGoToLine(num n) => "Titarnermut $n-mut ingerlagit";

// ---- eventAttendanceAdmin.alsoOnLine ----
// da (upstream, compiled): (n) => `st\xE5r ogs\xE5 p\xE5 linje ${n}`
// en (upstream, compiled): (n) => `also on line ${n}`
// kl (upstream, compiled): (n) => `st\xE5r ogs\xE5 p\xE5 linje ${n}`
String _daAlsoOnLine(num n) => "står også på linje $n";
String _enAlsoOnLine(num n) => "also on line $n";
String _klAlsoOnLine(num n) => "aamma titarnermi $n-mi";

// ---- eventAttendanceAdmin.tooMany ----
// da (upstream, compiled): (max) => `Listen kan h\xF8jst have ${max} adresser.`
// en (upstream, compiled): (max) => `The list can hold at most ${max} addresses.`
// kl (upstream, compiled): (max) => `Listen kan h\xF8jst have ${max} adresser.`
String _daTooMany(String max) => "Listen kan højst have $max adresser.";
String _enTooMany(String max) => "The list can hold at most $max addresses.";
String _klTooMany(String max) =>
    "Allattorsimaffimmi e-mailit $max sinnerlugit allanneqarsinnaanngillat.";

// ---- eventAttendanceAdmin.diff ----
// da (upstream, compiled): (added, removed) => `+${added} / \u2212${removed}`
// en (upstream, compiled): (added, removed) => `+${added} / \u2212${removed}`
// kl (upstream, compiled): (added, removed) => `+${added} / \u2212${removed}`
String _daDiff(num added, num removed) => "+$added / −$removed";
String _enDiff(num added, num removed) => "+$added / −$removed";
String _klDiff(num added, num removed) => "+$added / −$removed";

// ---- eventAttendanceAdmin.addedList ----
// da (upstream, compiled): (n) => `Tilf\xF8jes (${n})`
// en (upstream, compiled): (n) => `Added (${n})`
// kl (upstream, compiled): (n) => `Tilf\xF8jes (${n})`
String _daAddedList(num n) => "Tilføjes ($n)";
String _enAddedList(num n) => "Added ($n)";
String _klAddedList(num n) => "Ilanngunneqartut ($n)";

// ---- eventAttendanceAdmin.removedList ----
// da (upstream, compiled): (n) => `Fjernes (${n})`
// en (upstream, compiled): (n) => `Removed (${n})`
// kl (upstream, compiled): (n) => `Fjernes (${n})`
String _daRemovedList(num n) => "Fjernes ($n)";
String _enRemovedList(num n) => "Removed ($n)";
String _klRemovedList(num n) => "Peerneqartut ($n)";

// ---- eventAttendanceAdmin.savedList ----
// da (upstream, compiled): (added, removed, autoApproved) => `Listen er gemt: ${added} tilf\xF8jet, ${removed} fjernet` + (autoApproved > 0 ? `, ${autoApproved} ${autoApproved === 1 ? "anmodning" : "anmodninger"} godkendt automatisk.` : ".")
// en (upstream, compiled): (added, removed, autoApproved) => `The list is saved: ${added} added, ${removed} removed` + (autoApproved > 0 ? `, ${autoApproved} ${autoApproved === 1 ? "request" : "requests"} approved automatically.` : ".")
// kl (upstream, compiled): (added, removed, autoApproved) => `Listen er gemt: ${added} tilf\xF8jet, ${removed} fjernet` + (autoApproved > 0 ? `, ${autoApproved} ${autoApproved === 1 ? "anmodning" : "anmodninger"} godkendt automatisk.` : ".")
String _daSavedList(num added, num removed, num autoApproved) =>
    "Listen er gemt: $added tilføjet, $removed fjernet"
    "${autoApproved > 0 ? ", $autoApproved ${autoApproved == 1 ? "anmodning" : "anmodninger"} godkendt automatisk." : "."}";
String _enSavedList(num added, num removed, num autoApproved) =>
    "The list is saved: $added added, $removed removed"
    "${autoApproved > 0 ? ", $autoApproved ${autoApproved == 1 ? "request" : "requests"} approved automatically." : "."}";
String _klSavedList(num added, num removed, num autoApproved) =>
    "Allattorsimaffik toqqorneqarpoq: $added ilanngunneqarput, $removed peerneqarput"
    "${autoApproved > 0 ? ", qinnuteqaatit $autoApproved nammineq akuerineqarput." : "."}";

// ---- eventAttendanceAdmin.attendingOf ----
// da (upstream, compiled): (attending, total) => `${attending} af ${total} inviterede deltager`
// en (upstream, compiled): (attending, total) => `${attending} of ${total} invited are attending`
// kl (upstream, compiled): (attending, total) => `${attending} af ${total} inviterede deltager`
String _daAttendingOf(String attending, String total) =>
    "$attending af $total inviterede deltager";
String _enAttendingOf(String attending, String total) =>
    "$attending of $total invited are attending";
String _klAttendingOf(String attending, String total) =>
    "Qaaqqusat $total-niit $attending peqataapput";

// ---- eventAttendanceAdmin.restCounts ----
// da (upstream, compiled): (declined, notResponded) => `${declined} afvist \xB7 ${notResponded} har ikke svaret`
// en (upstream, compiled): (declined, notResponded) => `${declined} declined \xB7 ${notResponded} not responded`
// kl (upstream, compiled): (declined, notResponded) => `${declined} afvist \xB7 ${notResponded} har ikke svaret`
String _daRestCounts(String declined, String notResponded) =>
    "$declined afvist · $notResponded har ikke svaret";
String _enRestCounts(String declined, String notResponded) =>
    "$declined declined · $notResponded not responded";
String _klRestCounts(String declined, String notResponded) =>
    "$declined itigartinneqarsimapput · $notResponded akinngillat";

// ---- eventAttendanceAdmin.showMoreInvitees ----
// da (upstream, compiled): (n) => `Vis ${n} flere`
// en (upstream, compiled): (n) => `Show ${n} more`
// kl (upstream, compiled): (n) => `Vis ${n} flere`
String _daShowMoreInvitees(String n) => "Vis $n flere";
String _enShowMoreInvitees(String n) => "Show $n more";
String _klShowMoreInvitees(String n) => "Suli $n takukkit";

// ---- eventAttendanceAdmin.inviteOffBody ----
// da (upstream, compiled): (n) => `${n} ${n === 1 ? "ventende anmodning bliver godkendt" : "ventende anmodninger bliver godkendt"} (s\xE5 l\xE6nge der er pladser; resten bliver \u201Dinteresseret\u201D). Afviste forbliver afviste.`
// en (upstream, compiled): (n) => `${n} pending ${n === 1 ? "request" : "requests"} will be approved (as long as there are places; the rest become \u201Cinterested\u201D). Declined people stay declined.`
// kl (upstream, compiled): (n) => `${n} ${n === 1 ? "ventende anmodning bliver godkendt" : "ventende anmodninger bliver godkendt"} (s\xE5 l\xE6nge der er pladser; resten bliver \u201Dinteresseret\u201D). Afviste forbliver afviste.`
String _daInviteOffBody(num n) =>
    "$n ${n == 1 ? "ventende anmodning bliver godkendt" : "ventende anmodninger bliver godkendt"} (så længe der er pladser; resten bliver ”interesseret”). Afviste forbliver afviste.";
String _enInviteOffBody(num n) =>
    "$n pending ${n == 1 ? "request" : "requests"} will be approved (as long as there are places; the rest become “interested”). Declined people stay declined.";
String _klInviteOffBody(num n) =>
    "Qinnuteqaatit utaqqisut $n akuerineqassapput (inissaqartillugu; sinneri ”soqutiginnittunngorlutik”). Itigartitat itigartitaajuarput.";

// ---- eventAttendanceAdmin.requestsToJoinTab ----
// da (upstream, compiled): (n) => `Anmodninger om at deltage (${n})`
// en (upstream, compiled): (n) => `Requests to join (${n})`
// kl (upstream, compiled): (n) => `Anmodninger om at deltage (${n})`
String _daRequestsToJoinTab(num n) => "Anmodninger om at deltage ($n)";
String _enRequestsToJoinTab(num n) => "Requests to join ($n)";
String _klRequestsToJoinTab(num n) => "Peqataanissamut qinnuteqaatit ($n)";

// ---- eventAttendanceAdmin.approveOne ----
// da (upstream, compiled): (name) => `Godkend ${name}`
// en (upstream, compiled): (name) => `Approve ${name}`
// kl (upstream, compiled): (name) => `Godkend ${name}`
String _daApproveOne(String name) => "Godkend $name";
String _enApproveOne(String name) => "Approve $name";
String _klApproveOne(String name) => "$name akueruk";

// ---- eventAttendanceAdmin.declineOne ----
// da (upstream, compiled): (name) => `Afvis ${name}`
// en (upstream, compiled): (name) => `Decline ${name}`
// kl (upstream, compiled): (name) => `${name} itigartiguk`
String _daDeclineOne(String name) => "Afvis $name";
String _enDeclineOne(String name) => "Decline $name";
String _klDeclineOne(String name) => "$name itigartiguk";

// ---- eventAttendanceAdmin.approveAnywayOne ----
// da (upstream, compiled): (name) => `Godkend ${name} alligevel`
// en (upstream, compiled): (name) => `Approve ${name} anyway`
// kl (upstream, compiled): (name) => `Godkend ${name} alligevel`
String _daApproveAnywayOne(String name) => "Godkend $name alligevel";
String _enApproveAnywayOne(String name) => "Approve $name anyway";
String _klApproveAnywayOne(String name) => "$name akueriinnaruk";

// ---- eventAttendanceAdmin.select ----
// da (upstream, compiled): (name) => `V\xE6lg ${name}`
// en (upstream, compiled): (name) => `Select ${name}`
// kl (upstream, compiled): (name) => `V\xE6lg ${name}`
String _daSelect(String name) => "Vælg $name";
String _enSelect(String name) => "Select $name";
String _klSelect(String name) => "$name toqqaruk";

// ---- eventAttendanceAdmin.approveSelected ----
// da (upstream, compiled): (n) => `Godkend valgte (${n})`
// en (upstream, compiled): (n) => `Approve selected (${n})`
// kl (upstream, compiled): (n) => `Godkend valgte (${n})`
String _daApproveSelected(num n) => "Godkend valgte ($n)";
String _enApproveSelected(num n) => "Approve selected ($n)";
String _klApproveSelected(num n) => "Toqqakkat akuerikkit ($n)";

// ---- eventAttendanceAdmin.declineSelected ----
// da (upstream, compiled): (n) => `Afvis valgte (${n})`
// en (upstream, compiled): (n) => `Decline selected (${n})`
// kl (upstream, compiled): (n) => `Afvis valgte (${n})`
String _daDeclineSelected(num n) => "Afvis valgte ($n)";
String _enDeclineSelected(num n) => "Decline selected ($n)";
String _klDeclineSelected(num n) => "Toqqakkat itigartikkit ($n)";

// ---- eventAttendanceAdmin.requestedAt ----
// da (upstream, compiled): (when) => `Anmodede ${when}`
// en (upstream, compiled): (when) => `Asked ${when}`
// kl (upstream, compiled): (when) => `Anmodede ${when}`
String _daRequestedAt(String when) => "Anmodede $when";
String _enRequestedAt(String when) => "Asked $when";
String _klRequestedAt(String when) => "Qinnuteqarpoq $when";

// ---- eventAttendanceAdmin.declinedAt ----
// da (upstream, compiled): (when) => `Afvist ${when}`
// en (upstream, compiled): (when) => `Declined ${when}`
// kl (upstream, compiled): (when) => `Afvist ${when}`
String _daDeclinedAt(String when) => "Afvist $when";
String _enDeclinedAt(String when) => "Declined $when";
String _klDeclinedAt(String when) => "Itigartinneqarpoq $when";

// ---- eventAttendanceAdmin.writeTo ----
// da (upstream, compiled): (name) => `Skriv til ${name}`
// en (upstream, compiled): (name) => `Write to ${name}`
// kl (upstream, compiled): (name) => `Skriv til ${name}`
String _daWriteTo(String name) => "Skriv til $name";
String _enWriteTo(String name) => "Write to $name";
String _klWriteTo(String name) => "$name allaffigiuk";

// ---- eventAttendanceAdmin.moreSharedGroups ----
// da (upstream, compiled): (n) => `og ${n} flere`
// en (upstream, compiled): (n) => `and ${n} more`
// kl (upstream, compiled): (n) => `og ${n} flere`
String _daMoreSharedGroups(num n) => "og $n flere";
String _enMoreSharedGroups(num n) => "and $n more";
String _klMoreSharedGroups(num n) => "aammalu $n allat";

// ---- eventAttendanceAdmin.approvedN ----
// da (upstream, compiled): (n) => `${n} godkendt.`
// en (upstream, compiled): (n) => `${n} approved.`
// kl (upstream, compiled): (n) => `${n} godkendt.`
String _daApprovedN(num n) => "$n godkendt.";
String _enApprovedN(num n) => "$n approved.";
String _klApprovedN(num n) => "$n akuerineqarput.";

// ---- eventAttendanceAdmin.declinedN ----
// da (upstream, compiled): (n) => `${n} afvist.`
// en (upstream, compiled): (n) => `${n} declined.`
// kl (upstream, compiled): (n) => `${n} afvist.`
String _daDeclinedN(num n) => "$n afvist.";
String _enDeclinedN(num n) => "$n declined.";
String _klDeclinedN(num n) => "$n itigartinneqarput.";

// ---- eventAttendanceAdmin.declineTitle ----
// da (upstream, compiled): (n) => n === 1 ? "Afvis anmodningen" : `Afvis ${n} anmodninger`
// en (upstream, compiled): (n) => n === 1 ? "Decline the request" : `Decline ${n} requests`
// kl (upstream, compiled): (n) => n === 1 ? "Afvis anmodningen" : `Afvis ${n} anmodninger`
String _daDeclineTitle(num n) =>
    n == 1 ? "Afvis anmodningen" : "Afvis $n anmodninger";
String _enDeclineTitle(num n) =>
    n == 1 ? "Decline the request" : "Decline $n requests";
String _klDeclineTitle(num n) =>
    n == 1 ? "Qinnuteqaat itigartiguk" : "Qinnuteqaatit $n itigartikkit";

// ---- eventAttendanceAdmin.charCount ----
// da (upstream, compiled): (n, max) => `${n}/${max} tegn`
// en (upstream, compiled): (n, max) => `${n}/${max} characters`
// kl (upstream, compiled): (n, max) => `${n}/${max} tegn`
String _daCharCount(num n, num max) => "$n/$max tegn";
String _enCharCount(num n, num max) => "$n/$max characters";
String _klCharCount(num n, num max) => "$n/$max naqinnerit";

// ---- eventAttendanceAdmin.removeAttendee ----
// da (upstream, compiled): (name) => `Fjern ${name} fra deltagerne`
// en (upstream, compiled): (name) => `Remove ${name} from the attendees`
// kl (upstream, compiled): (name) => `Fjern ${name} fra deltagerne`
String _daRemoveAttendee(String name) => "Fjern $name fra deltagerne";
String _enRemoveAttendee(String name) => "Remove $name from the attendees";
String _klRemoveAttendee(String name) => "$name peqataasuniit peeruk";

// ---- eventAttendanceAdmin.removeTitle ----
// da (upstream, compiled): (name) => `Fjern ${name}?`
// en (upstream, compiled): (name) => `Remove ${name}?`
// kl (upstream, compiled): (name) => `Fjern ${name}?`
String _daRemoveTitle(String name) => "Fjern $name?";
String _enRemoveTitle(String name) => "Remove $name?";
String _klRemoveTitle(String name) => "$name peerniarpiuk?";
