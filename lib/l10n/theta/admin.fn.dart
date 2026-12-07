// HAND-WRITTEN Dart ports of the function messages in admin.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'admin.dart';

typedef AdminWaitingFn = String Function(Object? a0);
typedef AdminStrangersRevokedHintFn = String Function(Object? a0);
typedef AdminStrangersRevokedToggleFn = String Function(Object? a0);
typedef AdminLastDaysFn = String Function(Object? a0);
typedef AdminMembersFn = String Function(Object? a0);
typedef AdminGroupPostsFn = String Function(Object? a0);
typedef AdminInvitedByFn = String Function(Object? a0);
typedef AdminInvitedCountFn = String Function(Object? a0);
typedef AdminCanInviteToggleFn = String Function(Object? a0);
typedef AdminReviewAccountToggleFn = String Function(Object? a0);

// ---- admin.waiting ----
// da (upstream, compiled): (n) => `${n} venter`
// en (upstream, compiled): (n) => `${n} waiting`
// kl (upstream, compiled): (n) => `Utaqqisut ${n}`
String _daWaiting(Object? a0) => todoMessage('admin.waiting', [a0]);
String _enWaiting(Object? a0) => todoMessage('admin.waiting', [a0]);
String _klWaiting(Object? a0) => todoMessage('admin.waiting', [a0]);

// ---- admin.strangersRevokedHint ----
// da (upstream, compiled): (name) => `Sl\xE5et til kan ${name} kun starte samtaler med folk, de deler en gruppe med.`
// en (upstream, compiled): (name) => `When on, ${name} can only start conversations with people they share a group with.`
// kl (upstream, compiled): (name) => `Ikkussigukku ${name} inunnut eqimattami peqatiminut kisimi oqaloqatigiilersinnaavoq.`
String _daStrangersRevokedHint(Object? a0) => todoMessage('admin.strangersRevokedHint', [a0]);
String _enStrangersRevokedHint(Object? a0) => todoMessage('admin.strangersRevokedHint', [a0]);
String _klStrangersRevokedHint(Object? a0) => todoMessage('admin.strangersRevokedHint', [a0]);

// ---- admin.strangersRevokedToggle ----
// da (upstream, compiled): (on) => `M\xE5 ikke skrive til fremmede: ${on ? "Sl\xE5 fra" : "Sl\xE5 til"}`
// en (upstream, compiled): (on) => `May not write to strangers: ${on ? "Turn off" : "Turn on"}`
// kl (upstream, compiled): (on) => `Ilisarisimanngisaminut allassanngilaq: ${on ? "Qamikkiuk" : "Ikikkiuk"}`
String _daStrangersRevokedToggle(Object? a0) => todoMessage('admin.strangersRevokedToggle', [a0]);
String _enStrangersRevokedToggle(Object? a0) => todoMessage('admin.strangersRevokedToggle', [a0]);
String _klStrangersRevokedToggle(Object? a0) => todoMessage('admin.strangersRevokedToggle', [a0]);

// ---- admin.lastDays ----
// da (upstream, compiled): (days) => `Seneste ${days} dage`
// en (upstream, compiled): (days) => `Last ${days} days`
// kl (upstream, compiled): (days) => `Ullut ${days} kingulliit`
String _daLastDays(Object? a0) => todoMessage('admin.lastDays', [a0]);
String _enLastDays(Object? a0) => todoMessage('admin.lastDays', [a0]);
String _klLastDays(Object? a0) => todoMessage('admin.lastDays', [a0]);

// ---- admin.members ----
// da (upstream, compiled): (n) => `${n} medlemmer`
// en (upstream, compiled): (n) => n === 1 ? "1 member" : `${n} members`
// kl (upstream, compiled): (n) => n === 1 ? "ilaasortaq 1" : `ilaasortat ${n}`
String _daMembers(Object? a0) => todoMessage('admin.members', [a0]);
String _enMembers(Object? a0) => todoMessage('admin.members', [a0]);
String _klMembers(Object? a0) => todoMessage('admin.members', [a0]);

// ---- admin.groupPosts ----
// da (upstream, compiled): (n) => `${n} opslag`
// en (upstream, compiled): (n) => n === 1 ? "1 post" : `${n} posts`
// kl (upstream, compiled): (n) => n === 1 ? "allagarsiussaq 1" : `allagarsiussat ${n}`
String _daGroupPosts(Object? a0) => todoMessage('admin.groupPosts', [a0]);
String _enGroupPosts(Object? a0) => todoMessage('admin.groupPosts', [a0]);
String _klGroupPosts(Object? a0) => todoMessage('admin.groupPosts', [a0]);

// ---- admin.invitedBy ----
// da (upstream, compiled): (name) => `Inviteret af ${name}`
// en (upstream, compiled): (name) => `Invited by ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} qaaqquaa`
String _daInvitedBy(Object? a0) => todoMessage('admin.invitedBy', [a0]);
String _enInvitedBy(Object? a0) => todoMessage('admin.invitedBy', [a0]);
String _klInvitedBy(Object? a0) => todoMessage('admin.invitedBy', [a0]);

// ---- admin.invitedCount ----
// da (upstream, compiled): (n) => `Har inviteret ${n}`
// en (upstream, compiled): (n) => `Has invited ${n}`
// kl (upstream, compiled): (n) => `Qaaqqusisimavoq: ${n}`
String _daInvitedCount(Object? a0) => todoMessage('admin.invitedCount', [a0]);
String _enInvitedCount(Object? a0) => todoMessage('admin.invitedCount', [a0]);
String _klInvitedCount(Object? a0) => todoMessage('admin.invitedCount', [a0]);

// ---- admin.canInviteToggle ----
// da (upstream, compiled): (on) => `Kan invitere: ${on ? "Sl\xE5 fra" : "Sl\xE5 til"}`
// en (upstream, compiled): (on) => `Can invite: ${on ? "Turn off" : "Turn on"}`
// kl (upstream, compiled): (on) => `Qaaqqusisinnaavoq: ${on ? "Qamikkiuk" : "Ikikkiuk"}`
String _daCanInviteToggle(Object? a0) => todoMessage('admin.canInviteToggle', [a0]);
String _enCanInviteToggle(Object? a0) => todoMessage('admin.canInviteToggle', [a0]);
String _klCanInviteToggle(Object? a0) => todoMessage('admin.canInviteToggle', [a0]);

// ---- admin.reviewAccountToggle ----
// da (upstream, compiled): (on) => `App-review-konto: ${on ? "Sl\xE5 fra" : "Sl\xE5 til"}`
// en (upstream, compiled): (on) => `App review account: ${on ? "Turn off" : "Turn on"}`
// kl (upstream, compiled): (on) => `App-review-kontoq: ${on ? "Qamikkiuk" : "Ikikkiuk"}`
String _daReviewAccountToggle(Object? a0) => todoMessage('admin.reviewAccountToggle', [a0]);
String _enReviewAccountToggle(Object? a0) => todoMessage('admin.reviewAccountToggle', [a0]);
String _klReviewAccountToggle(Object? a0) => todoMessage('admin.reviewAccountToggle', [a0]);
