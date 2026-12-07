// HAND-WRITTEN Dart ports of the function messages in eventAttendanceAdmin.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'event_attendance_admin.dart';

typedef EventAttendanceAdminPreviewFn = String Function(Object? a0, Object? a1, Object? a2);
typedef EventAttendanceAdminLineNFn = String Function(Object? a0);
typedef EventAttendanceAdminGoToLineFn = String Function(Object? a0);
typedef EventAttendanceAdminAlsoOnLineFn = String Function(Object? a0);
typedef EventAttendanceAdminTooManyFn = String Function(Object? a0);
typedef EventAttendanceAdminDiffFn = String Function(Object? a0, Object? a1);
typedef EventAttendanceAdminAddedListFn = String Function(Object? a0);
typedef EventAttendanceAdminRemovedListFn = String Function(Object? a0);
typedef EventAttendanceAdminSavedListFn = String Function(Object? a0, Object? a1, Object? a2);
typedef EventAttendanceAdminAttendingOfFn = String Function(Object? a0, Object? a1);
typedef EventAttendanceAdminRestCountsFn = String Function(Object? a0, Object? a1);
typedef EventAttendanceAdminShowMoreInviteesFn = String Function(Object? a0);
typedef EventAttendanceAdminInviteOffBodyFn = String Function(Object? a0);
typedef EventAttendanceAdminRequestsToJoinTabFn = String Function(Object? a0);
typedef EventAttendanceAdminApproveOneFn = String Function(Object? a0);
typedef EventAttendanceAdminDeclineOneFn = String Function(Object? a0);
typedef EventAttendanceAdminApproveAnywayOneFn = String Function(Object? a0);
typedef EventAttendanceAdminSelectFn = String Function(Object? a0);
typedef EventAttendanceAdminApproveSelectedFn = String Function(Object? a0);
typedef EventAttendanceAdminDeclineSelectedFn = String Function(Object? a0);
typedef EventAttendanceAdminRequestedAtFn = String Function(Object? a0);
typedef EventAttendanceAdminDeclinedAtFn = String Function(Object? a0);
typedef EventAttendanceAdminWriteToFn = String Function(Object? a0);
typedef EventAttendanceAdminMoreSharedGroupsFn = String Function(Object? a0);
typedef EventAttendanceAdminApprovedNFn = String Function(Object? a0);
typedef EventAttendanceAdminDeclinedNFn = String Function(Object? a0);
typedef EventAttendanceAdminDeclineTitleFn = String Function(Object? a0);
typedef EventAttendanceAdminCharCountFn = String Function(Object? a0, Object? a1);
typedef EventAttendanceAdminRemoveAttendeeFn = String Function(Object? a0);
typedef EventAttendanceAdminRemoveTitleFn = String Function(Object? a0);

// ---- eventAttendanceAdmin.preview ----
// da (upstream, compiled): (valid, invalid, duplicates) => `${valid} ${valid === 1 ? "gyldig" : "gyldige"}, ${invalid} ${invalid === 1 ? "ugyldig" : "ugyldige"}, ${duplicates} ${duplicates === 1 ? "dublet" : "dubletter"}`
// en (upstream, compiled): (valid, invalid, duplicates) => `${valid} valid, ${invalid} invalid, ${duplicates} ${duplicates === 1 ? "duplicate" : "duplicates"}`
// kl (upstream, compiled): (valid, invalid, duplicates) => `${valid} ${valid === 1 ? "gyldig" : "gyldige"}, ${invalid} ${invalid === 1 ? "ugyldig" : "ugyldige"}, ${duplicates} ${duplicates === 1 ? "dublet" : "dubletter"}`
String _daPreview(Object? a0, Object? a1, Object? a2) => todoMessage('eventAttendanceAdmin.preview', [a0, a1, a2]);
String _enPreview(Object? a0, Object? a1, Object? a2) => todoMessage('eventAttendanceAdmin.preview', [a0, a1, a2]);
String _klPreview(Object? a0, Object? a1, Object? a2) => todoMessage('eventAttendanceAdmin.preview', [a0, a1, a2]);

// ---- eventAttendanceAdmin.lineN ----
// da (upstream, compiled): (n) => `Linje ${n}`
// en (upstream, compiled): (n) => `Line ${n}`
// kl (upstream, compiled): (n) => `Linje ${n}`
String _daLineN(Object? a0) => todoMessage('eventAttendanceAdmin.lineN', [a0]);
String _enLineN(Object? a0) => todoMessage('eventAttendanceAdmin.lineN', [a0]);
String _klLineN(Object? a0) => todoMessage('eventAttendanceAdmin.lineN', [a0]);

// ---- eventAttendanceAdmin.goToLine ----
// da (upstream, compiled): (n) => `G\xE5 til linje ${n}`
// en (upstream, compiled): (n) => `Go to line ${n}`
// kl (upstream, compiled): (n) => `G\xE5 til linje ${n}`
String _daGoToLine(Object? a0) => todoMessage('eventAttendanceAdmin.goToLine', [a0]);
String _enGoToLine(Object? a0) => todoMessage('eventAttendanceAdmin.goToLine', [a0]);
String _klGoToLine(Object? a0) => todoMessage('eventAttendanceAdmin.goToLine', [a0]);

// ---- eventAttendanceAdmin.alsoOnLine ----
// da (upstream, compiled): (n) => `st\xE5r ogs\xE5 p\xE5 linje ${n}`
// en (upstream, compiled): (n) => `also on line ${n}`
// kl (upstream, compiled): (n) => `st\xE5r ogs\xE5 p\xE5 linje ${n}`
String _daAlsoOnLine(Object? a0) => todoMessage('eventAttendanceAdmin.alsoOnLine', [a0]);
String _enAlsoOnLine(Object? a0) => todoMessage('eventAttendanceAdmin.alsoOnLine', [a0]);
String _klAlsoOnLine(Object? a0) => todoMessage('eventAttendanceAdmin.alsoOnLine', [a0]);

// ---- eventAttendanceAdmin.tooMany ----
// da (upstream, compiled): (max) => `Listen kan h\xF8jst have ${max} adresser.`
// en (upstream, compiled): (max) => `The list can hold at most ${max} addresses.`
// kl (upstream, compiled): (max) => `Listen kan h\xF8jst have ${max} adresser.`
String _daTooMany(Object? a0) => todoMessage('eventAttendanceAdmin.tooMany', [a0]);
String _enTooMany(Object? a0) => todoMessage('eventAttendanceAdmin.tooMany', [a0]);
String _klTooMany(Object? a0) => todoMessage('eventAttendanceAdmin.tooMany', [a0]);

// ---- eventAttendanceAdmin.diff ----
// da (upstream, compiled): (added, removed) => `+${added} / \u2212${removed}`
// en (upstream, compiled): (added, removed) => `+${added} / \u2212${removed}`
// kl (upstream, compiled): (added, removed) => `+${added} / \u2212${removed}`
String _daDiff(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.diff', [a0, a1]);
String _enDiff(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.diff', [a0, a1]);
String _klDiff(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.diff', [a0, a1]);

// ---- eventAttendanceAdmin.addedList ----
// da (upstream, compiled): (n) => `Tilf\xF8jes (${n})`
// en (upstream, compiled): (n) => `Added (${n})`
// kl (upstream, compiled): (n) => `Tilf\xF8jes (${n})`
String _daAddedList(Object? a0) => todoMessage('eventAttendanceAdmin.addedList', [a0]);
String _enAddedList(Object? a0) => todoMessage('eventAttendanceAdmin.addedList', [a0]);
String _klAddedList(Object? a0) => todoMessage('eventAttendanceAdmin.addedList', [a0]);

// ---- eventAttendanceAdmin.removedList ----
// da (upstream, compiled): (n) => `Fjernes (${n})`
// en (upstream, compiled): (n) => `Removed (${n})`
// kl (upstream, compiled): (n) => `Fjernes (${n})`
String _daRemovedList(Object? a0) => todoMessage('eventAttendanceAdmin.removedList', [a0]);
String _enRemovedList(Object? a0) => todoMessage('eventAttendanceAdmin.removedList', [a0]);
String _klRemovedList(Object? a0) => todoMessage('eventAttendanceAdmin.removedList', [a0]);

// ---- eventAttendanceAdmin.savedList ----
// da (upstream, compiled): (added, removed, autoApproved) => `Listen er gemt: ${added} tilf\xF8jet, ${removed} fjernet` + (autoApproved > 0 ? `, ${autoApproved} ${autoApproved === 1 ? "anmodning" : "anmodninger"} godkendt automatisk.` : ".")
// en (upstream, compiled): (added, removed, autoApproved) => `The list is saved: ${added} added, ${removed} removed` + (autoApproved > 0 ? `, ${autoApproved} ${autoApproved === 1 ? "request" : "requests"} approved automatically.` : ".")
// kl (upstream, compiled): (added, removed, autoApproved) => `Listen er gemt: ${added} tilf\xF8jet, ${removed} fjernet` + (autoApproved > 0 ? `, ${autoApproved} ${autoApproved === 1 ? "anmodning" : "anmodninger"} godkendt automatisk.` : ".")
String _daSavedList(Object? a0, Object? a1, Object? a2) => todoMessage('eventAttendanceAdmin.savedList', [a0, a1, a2]);
String _enSavedList(Object? a0, Object? a1, Object? a2) => todoMessage('eventAttendanceAdmin.savedList', [a0, a1, a2]);
String _klSavedList(Object? a0, Object? a1, Object? a2) => todoMessage('eventAttendanceAdmin.savedList', [a0, a1, a2]);

// ---- eventAttendanceAdmin.attendingOf ----
// da (upstream, compiled): (attending, total) => `${attending} af ${total} inviterede deltager`
// en (upstream, compiled): (attending, total) => `${attending} of ${total} invited are attending`
// kl (upstream, compiled): (attending, total) => `${attending} af ${total} inviterede deltager`
String _daAttendingOf(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.attendingOf', [a0, a1]);
String _enAttendingOf(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.attendingOf', [a0, a1]);
String _klAttendingOf(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.attendingOf', [a0, a1]);

// ---- eventAttendanceAdmin.restCounts ----
// da (upstream, compiled): (declined, notResponded) => `${declined} afvist \xB7 ${notResponded} har ikke svaret`
// en (upstream, compiled): (declined, notResponded) => `${declined} declined \xB7 ${notResponded} not responded`
// kl (upstream, compiled): (declined, notResponded) => `${declined} afvist \xB7 ${notResponded} har ikke svaret`
String _daRestCounts(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.restCounts', [a0, a1]);
String _enRestCounts(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.restCounts', [a0, a1]);
String _klRestCounts(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.restCounts', [a0, a1]);

// ---- eventAttendanceAdmin.showMoreInvitees ----
// da (upstream, compiled): (n) => `Vis ${n} flere`
// en (upstream, compiled): (n) => `Show ${n} more`
// kl (upstream, compiled): (n) => `Vis ${n} flere`
String _daShowMoreInvitees(Object? a0) => todoMessage('eventAttendanceAdmin.showMoreInvitees', [a0]);
String _enShowMoreInvitees(Object? a0) => todoMessage('eventAttendanceAdmin.showMoreInvitees', [a0]);
String _klShowMoreInvitees(Object? a0) => todoMessage('eventAttendanceAdmin.showMoreInvitees', [a0]);

// ---- eventAttendanceAdmin.inviteOffBody ----
// da (upstream, compiled): (n) => `${n} ${n === 1 ? "ventende anmodning bliver godkendt" : "ventende anmodninger bliver godkendt"} (s\xE5 l\xE6nge der er pladser; resten bliver \u201Dinteresseret\u201D). Afviste forbliver afviste.`
// en (upstream, compiled): (n) => `${n} pending ${n === 1 ? "request" : "requests"} will be approved (as long as there are places; the rest become \u201Cinterested\u201D). Declined people stay declined.`
// kl (upstream, compiled): (n) => `${n} ${n === 1 ? "ventende anmodning bliver godkendt" : "ventende anmodninger bliver godkendt"} (s\xE5 l\xE6nge der er pladser; resten bliver \u201Dinteresseret\u201D). Afviste forbliver afviste.`
String _daInviteOffBody(Object? a0) => todoMessage('eventAttendanceAdmin.inviteOffBody', [a0]);
String _enInviteOffBody(Object? a0) => todoMessage('eventAttendanceAdmin.inviteOffBody', [a0]);
String _klInviteOffBody(Object? a0) => todoMessage('eventAttendanceAdmin.inviteOffBody', [a0]);

// ---- eventAttendanceAdmin.requestsToJoinTab ----
// da (upstream, compiled): (n) => `Anmodninger om at deltage (${n})`
// en (upstream, compiled): (n) => `Requests to join (${n})`
// kl (upstream, compiled): (n) => `Anmodninger om at deltage (${n})`
String _daRequestsToJoinTab(Object? a0) => todoMessage('eventAttendanceAdmin.requestsToJoinTab', [a0]);
String _enRequestsToJoinTab(Object? a0) => todoMessage('eventAttendanceAdmin.requestsToJoinTab', [a0]);
String _klRequestsToJoinTab(Object? a0) => todoMessage('eventAttendanceAdmin.requestsToJoinTab', [a0]);

// ---- eventAttendanceAdmin.approveOne ----
// da (upstream, compiled): (name) => `Godkend ${name}`
// en (upstream, compiled): (name) => `Approve ${name}`
// kl (upstream, compiled): (name) => `Godkend ${name}`
String _daApproveOne(Object? a0) => todoMessage('eventAttendanceAdmin.approveOne', [a0]);
String _enApproveOne(Object? a0) => todoMessage('eventAttendanceAdmin.approveOne', [a0]);
String _klApproveOne(Object? a0) => todoMessage('eventAttendanceAdmin.approveOne', [a0]);

// ---- eventAttendanceAdmin.declineOne ----
// da (upstream, compiled): (name) => `Afvis ${name}`
// en (upstream, compiled): (name) => `Decline ${name}`
// kl (upstream, compiled): (name) => `${name} itigartiguk`
String _daDeclineOne(Object? a0) => todoMessage('eventAttendanceAdmin.declineOne', [a0]);
String _enDeclineOne(Object? a0) => todoMessage('eventAttendanceAdmin.declineOne', [a0]);
String _klDeclineOne(Object? a0) => todoMessage('eventAttendanceAdmin.declineOne', [a0]);

// ---- eventAttendanceAdmin.approveAnywayOne ----
// da (upstream, compiled): (name) => `Godkend ${name} alligevel`
// en (upstream, compiled): (name) => `Approve ${name} anyway`
// kl (upstream, compiled): (name) => `Godkend ${name} alligevel`
String _daApproveAnywayOne(Object? a0) => todoMessage('eventAttendanceAdmin.approveAnywayOne', [a0]);
String _enApproveAnywayOne(Object? a0) => todoMessage('eventAttendanceAdmin.approveAnywayOne', [a0]);
String _klApproveAnywayOne(Object? a0) => todoMessage('eventAttendanceAdmin.approveAnywayOne', [a0]);

// ---- eventAttendanceAdmin.select ----
// da (upstream, compiled): (name) => `V\xE6lg ${name}`
// en (upstream, compiled): (name) => `Select ${name}`
// kl (upstream, compiled): (name) => `V\xE6lg ${name}`
String _daSelect(Object? a0) => todoMessage('eventAttendanceAdmin.select', [a0]);
String _enSelect(Object? a0) => todoMessage('eventAttendanceAdmin.select', [a0]);
String _klSelect(Object? a0) => todoMessage('eventAttendanceAdmin.select', [a0]);

// ---- eventAttendanceAdmin.approveSelected ----
// da (upstream, compiled): (n) => `Godkend valgte (${n})`
// en (upstream, compiled): (n) => `Approve selected (${n})`
// kl (upstream, compiled): (n) => `Godkend valgte (${n})`
String _daApproveSelected(Object? a0) => todoMessage('eventAttendanceAdmin.approveSelected', [a0]);
String _enApproveSelected(Object? a0) => todoMessage('eventAttendanceAdmin.approveSelected', [a0]);
String _klApproveSelected(Object? a0) => todoMessage('eventAttendanceAdmin.approveSelected', [a0]);

// ---- eventAttendanceAdmin.declineSelected ----
// da (upstream, compiled): (n) => `Afvis valgte (${n})`
// en (upstream, compiled): (n) => `Decline selected (${n})`
// kl (upstream, compiled): (n) => `Afvis valgte (${n})`
String _daDeclineSelected(Object? a0) => todoMessage('eventAttendanceAdmin.declineSelected', [a0]);
String _enDeclineSelected(Object? a0) => todoMessage('eventAttendanceAdmin.declineSelected', [a0]);
String _klDeclineSelected(Object? a0) => todoMessage('eventAttendanceAdmin.declineSelected', [a0]);

// ---- eventAttendanceAdmin.requestedAt ----
// da (upstream, compiled): (when) => `Anmodede ${when}`
// en (upstream, compiled): (when) => `Asked ${when}`
// kl (upstream, compiled): (when) => `Anmodede ${when}`
String _daRequestedAt(Object? a0) => todoMessage('eventAttendanceAdmin.requestedAt', [a0]);
String _enRequestedAt(Object? a0) => todoMessage('eventAttendanceAdmin.requestedAt', [a0]);
String _klRequestedAt(Object? a0) => todoMessage('eventAttendanceAdmin.requestedAt', [a0]);

// ---- eventAttendanceAdmin.declinedAt ----
// da (upstream, compiled): (when) => `Afvist ${when}`
// en (upstream, compiled): (when) => `Declined ${when}`
// kl (upstream, compiled): (when) => `Afvist ${when}`
String _daDeclinedAt(Object? a0) => todoMessage('eventAttendanceAdmin.declinedAt', [a0]);
String _enDeclinedAt(Object? a0) => todoMessage('eventAttendanceAdmin.declinedAt', [a0]);
String _klDeclinedAt(Object? a0) => todoMessage('eventAttendanceAdmin.declinedAt', [a0]);

// ---- eventAttendanceAdmin.writeTo ----
// da (upstream, compiled): (name) => `Skriv til ${name}`
// en (upstream, compiled): (name) => `Write to ${name}`
// kl (upstream, compiled): (name) => `Skriv til ${name}`
String _daWriteTo(Object? a0) => todoMessage('eventAttendanceAdmin.writeTo', [a0]);
String _enWriteTo(Object? a0) => todoMessage('eventAttendanceAdmin.writeTo', [a0]);
String _klWriteTo(Object? a0) => todoMessage('eventAttendanceAdmin.writeTo', [a0]);

// ---- eventAttendanceAdmin.moreSharedGroups ----
// da (upstream, compiled): (n) => `og ${n} flere`
// en (upstream, compiled): (n) => `and ${n} more`
// kl (upstream, compiled): (n) => `og ${n} flere`
String _daMoreSharedGroups(Object? a0) => todoMessage('eventAttendanceAdmin.moreSharedGroups', [a0]);
String _enMoreSharedGroups(Object? a0) => todoMessage('eventAttendanceAdmin.moreSharedGroups', [a0]);
String _klMoreSharedGroups(Object? a0) => todoMessage('eventAttendanceAdmin.moreSharedGroups', [a0]);

// ---- eventAttendanceAdmin.approvedN ----
// da (upstream, compiled): (n) => `${n} godkendt.`
// en (upstream, compiled): (n) => `${n} approved.`
// kl (upstream, compiled): (n) => `${n} godkendt.`
String _daApprovedN(Object? a0) => todoMessage('eventAttendanceAdmin.approvedN', [a0]);
String _enApprovedN(Object? a0) => todoMessage('eventAttendanceAdmin.approvedN', [a0]);
String _klApprovedN(Object? a0) => todoMessage('eventAttendanceAdmin.approvedN', [a0]);

// ---- eventAttendanceAdmin.declinedN ----
// da (upstream, compiled): (n) => `${n} afvist.`
// en (upstream, compiled): (n) => `${n} declined.`
// kl (upstream, compiled): (n) => `${n} afvist.`
String _daDeclinedN(Object? a0) => todoMessage('eventAttendanceAdmin.declinedN', [a0]);
String _enDeclinedN(Object? a0) => todoMessage('eventAttendanceAdmin.declinedN', [a0]);
String _klDeclinedN(Object? a0) => todoMessage('eventAttendanceAdmin.declinedN', [a0]);

// ---- eventAttendanceAdmin.declineTitle ----
// da (upstream, compiled): (n) => n === 1 ? "Afvis anmodningen" : `Afvis ${n} anmodninger`
// en (upstream, compiled): (n) => n === 1 ? "Decline the request" : `Decline ${n} requests`
// kl (upstream, compiled): (n) => n === 1 ? "Afvis anmodningen" : `Afvis ${n} anmodninger`
String _daDeclineTitle(Object? a0) => todoMessage('eventAttendanceAdmin.declineTitle', [a0]);
String _enDeclineTitle(Object? a0) => todoMessage('eventAttendanceAdmin.declineTitle', [a0]);
String _klDeclineTitle(Object? a0) => todoMessage('eventAttendanceAdmin.declineTitle', [a0]);

// ---- eventAttendanceAdmin.charCount ----
// da (upstream, compiled): (n, max) => `${n}/${max} tegn`
// en (upstream, compiled): (n, max) => `${n}/${max} characters`
// kl (upstream, compiled): (n, max) => `${n}/${max} tegn`
String _daCharCount(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.charCount', [a0, a1]);
String _enCharCount(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.charCount', [a0, a1]);
String _klCharCount(Object? a0, Object? a1) => todoMessage('eventAttendanceAdmin.charCount', [a0, a1]);

// ---- eventAttendanceAdmin.removeAttendee ----
// da (upstream, compiled): (name) => `Fjern ${name} fra deltagerne`
// en (upstream, compiled): (name) => `Remove ${name} from the attendees`
// kl (upstream, compiled): (name) => `Fjern ${name} fra deltagerne`
String _daRemoveAttendee(Object? a0) => todoMessage('eventAttendanceAdmin.removeAttendee', [a0]);
String _enRemoveAttendee(Object? a0) => todoMessage('eventAttendanceAdmin.removeAttendee', [a0]);
String _klRemoveAttendee(Object? a0) => todoMessage('eventAttendanceAdmin.removeAttendee', [a0]);

// ---- eventAttendanceAdmin.removeTitle ----
// da (upstream, compiled): (name) => `Fjern ${name}?`
// en (upstream, compiled): (name) => `Remove ${name}?`
// kl (upstream, compiled): (name) => `Fjern ${name}?`
String _daRemoveTitle(Object? a0) => todoMessage('eventAttendanceAdmin.removeTitle', [a0]);
String _enRemoveTitle(Object? a0) => todoMessage('eventAttendanceAdmin.removeTitle', [a0]);
String _klRemoveTitle(Object? a0) => todoMessage('eventAttendanceAdmin.removeTitle', [a0]);
