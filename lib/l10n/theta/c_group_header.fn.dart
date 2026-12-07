// HAND-WRITTEN Dart ports of the function messages in cGroupHeader.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_header.dart';

/// [level] is a privacy level (`public`, `public_group`, `private`, …); null
/// for one it does not know.
typedef CGroupHeaderPrivacyFn = String? Function(String level);
typedef CGroupHeaderGroupChatUnreadFn = String Function(num n);
typedef CGroupHeaderSeeAllMembersFn = String Function(String more);
typedef CGroupHeaderWaitingFn = String Function(num n);
typedef CGroupHeaderWithdrawBodyFn = String Function(String group);
typedef CGroupHeaderLeaveBodyFn = String Function(String group);

// ---- cGroupHeader.privacy ----
String? _daPrivacy(String level) => const {
      'public': 'Offentlig',
      'public_group': 'Offentlig',
      'private': 'Privat',
      'private_group': 'Privat',
      'restricted': 'Begrænset',
      'restricted_group': 'Begrænset',
      'secret_group': 'Skjult',
    }[level];
String? _enPrivacy(String level) => const {
      'public': 'Public',
      'public_group': 'Public',
      'private': 'Private',
      'private_group': 'Private',
      'restricted': 'Restricted',
      'restricted_group': 'Restricted',
      'secret_group': 'Hidden',
    }[level];
String? _klPrivacy(String level) => const {
      'public': 'Tamanut ammasoq',
      'public_group': 'Tamanut ammasoq',
      'private': 'Matoqqasoq',
      'private_group': 'Matoqqasoq',
      'restricted': 'Killilik',
      'restricted_group': 'Killilik',
      'secret_group': 'Toqqortaq',
    }[level];

// ---- cGroupHeader.groupChatUnread ----
String _daGroupChatUnread(num n) => n == 1 ? '1 ulæst besked' : '$n ulæste beskeder';
String _enGroupChatUnread(num n) => n == 1 ? '1 unread message' : '$n unread messages';
String _klGroupChatUnread(num n) =>
    n == 1 ? 'Oqariartuut atuarneqarsimanngitsoq 1' : 'Oqariartuutit atuarneqarsimanngitsut $n';

// ---- cGroupHeader.seeAllMembers ----
String _daSeeAllMembers(String more) => '$more — se alle medlemmer';
String _enSeeAllMembers(String more) => '$more — see all members';
String _klSeeAllMembers(String more) => '$more — ilaasortat tamaasa takukkit';

// ---- cGroupHeader.waiting ----
String _daWaiting(num n) => '$n venter';
String _enWaiting(num n) => '$n waiting';
String _klWaiting(num n) => 'Utaqqisut $n';

// ---- cGroupHeader.withdrawBody ----
String _daWithdrawBody(String group) =>
    'Din anmodning om at blive medlem af $group bliver slettet, og administratorerne ser den ikke længere. Du kan altid anmode igen.';
String _enWithdrawBody(String group) =>
    "Your request to join $group will be deleted, and the admins won't see it any more. You can always ask again.";
String _klWithdrawBody(String group) =>
    '$group: ilaasortanngornissamut qinnuteqaatit peerneqassaaq, aqutsisullu takujunnaassavaat. Qinnuteqaqqissinnaajuarputit.';

// ---- cGroupHeader.leaveBody ----
String _daLeaveBody(String group) =>
    'Du vil ikke længere være medlem af $group, og du kan ikke skrive i gruppen. Du kan bede om at blive medlem igen senere.';
String _enLeaveBody(String group) =>
    "You'll no longer be a member of $group, and you won't be able to post in the group. You can ask to join again later.";
String _klLeaveBody(String group) =>
    '$group: ilaasortaajunnaassaatit, eqimattanilu allassinnaajunnaassaatit. Kingusinnerusukkut ilaasortanngoqqinnissamut qinnuteqarsinnaavutit.';
