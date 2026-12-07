// HAND-WRITTEN Dart ports of the function messages in admin.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'admin.dart';

typedef AdminWaitingFn = String Function(num n);
typedef AdminStrangersRevokedHintFn = String Function(String name);
typedef AdminStrangersRevokedToggleFn = String Function(bool on);
typedef AdminLastDaysFn = String Function(num days);
typedef AdminMembersFn = String Function(num n);
typedef AdminGroupPostsFn = String Function(num n);
typedef AdminInvitedByFn = String Function(String name);
typedef AdminInvitedCountFn = String Function(num n);
typedef AdminCanInviteToggleFn = String Function(bool on);
typedef AdminReviewAccountToggleFn = String Function(bool on);

// ---- admin.waiting ----
String _daWaiting(num n) => '$n venter';
String _enWaiting(num n) => '$n waiting';
String _klWaiting(num n) => 'Utaqqisut $n';

// ---- admin.strangersRevokedHint ----
String _daStrangersRevokedHint(String name) =>
    'Slået til kan $name kun starte samtaler med folk, de deler en gruppe med.';
String _enStrangersRevokedHint(String name) =>
    'When on, $name can only start conversations with people they share a group with.';
String _klStrangersRevokedHint(String name) =>
    'Ikkussigukku $name inunnut eqimattami peqatiminut kisimi oqaloqatigiilersinnaavoq.';

// ---- admin.strangersRevokedToggle ----
String _daStrangersRevokedToggle(bool on) =>
    'Må ikke skrive til fremmede: ${on ? 'Slå fra' : 'Slå til'}';
String _enStrangersRevokedToggle(bool on) =>
    'May not write to strangers: ${on ? 'Turn off' : 'Turn on'}';
String _klStrangersRevokedToggle(bool on) =>
    'Ilisarisimanngisaminut allassanngilaq: ${on ? 'Qamikkiuk' : 'Ikikkiuk'}';

// ---- admin.lastDays ----
String _daLastDays(num days) => 'Seneste $days dage';
String _enLastDays(num days) => 'Last $days days';
String _klLastDays(num days) => 'Ullut $days kingulliit';

// ---- admin.members ----
String _daMembers(num n) => '$n medlemmer';
String _enMembers(num n) => n == 1 ? '1 member' : '$n members';
String _klMembers(num n) => n == 1 ? 'ilaasortaq 1' : 'ilaasortat $n';

// ---- admin.groupPosts ----
String _daGroupPosts(num n) => '$n opslag';
String _enGroupPosts(num n) => n == 1 ? '1 post' : '$n posts';
String _klGroupPosts(num n) =>
    n == 1 ? 'allagarsiussaq 1' : 'allagarsiussat $n';

// ---- admin.invitedBy ----
String _daInvitedBy(String name) => 'Inviteret af $name';
String _enInvitedBy(String name) => 'Invited by $name';
String _klInvitedBy(String name) => '${klCase(name, '-p', '-ip')} qaaqquaa';

// ---- admin.invitedCount ----
String _daInvitedCount(num n) => 'Har inviteret $n';
String _enInvitedCount(num n) => 'Has invited $n';
String _klInvitedCount(num n) => 'Qaaqqusisimavoq: $n';

// ---- admin.canInviteToggle ----
String _daCanInviteToggle(bool on) =>
    'Kan invitere: ${on ? 'Slå fra' : 'Slå til'}';
String _enCanInviteToggle(bool on) =>
    'Can invite: ${on ? 'Turn off' : 'Turn on'}';
String _klCanInviteToggle(bool on) =>
    'Qaaqqusisinnaavoq: ${on ? 'Qamikkiuk' : 'Ikikkiuk'}';

// ---- admin.reviewAccountToggle ----
String _daReviewAccountToggle(bool on) =>
    'App-review-konto: ${on ? 'Slå fra' : 'Slå til'}';
String _enReviewAccountToggle(bool on) =>
    'App review account: ${on ? 'Turn off' : 'Turn on'}';
String _klReviewAccountToggle(bool on) =>
    'App-review-kontoq: ${on ? 'Qamikkiuk' : 'Ikikkiuk'}';
