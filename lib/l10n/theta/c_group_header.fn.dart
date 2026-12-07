// HAND-WRITTEN Dart ports of the function messages in cGroupHeader.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_group_header.dart';

typedef CGroupHeaderPrivacyFn = String Function(Object? a0);
typedef CGroupHeaderGroupChatUnreadFn = String Function(Object? a0);
typedef CGroupHeaderSeeAllMembersFn = String Function(Object? a0);
typedef CGroupHeaderWaitingFn = String Function(Object? a0);
typedef CGroupHeaderWithdrawBodyFn = String Function(Object? a0);
typedef CGroupHeaderLeaveBodyFn = String Function(Object? a0);

// ---- cGroupHeader.privacy ----
// da (upstream, compiled): (level) => PRIVACY_DA[level]
// en (upstream, compiled): (level) => PRIVACY_EN[level]
// kl (upstream, compiled): (level) => PRIVACY_KL[level]
String _daPrivacy(Object? a0) => todoMessage('cGroupHeader.privacy', [a0]);
String _enPrivacy(Object? a0) => todoMessage('cGroupHeader.privacy', [a0]);
String _klPrivacy(Object? a0) => todoMessage('cGroupHeader.privacy', [a0]);

// ---- cGroupHeader.groupChatUnread ----
// da (upstream, compiled): (n) => n === 1 ? "1 ul\xE6st besked" : `${n} ul\xE6ste beskeder`
// en (upstream, compiled): (n) => n === 1 ? "1 unread message" : `${n} unread messages`
// kl (upstream, compiled): (n) => n === 1 ? "Oqariartuut atuarneqarsimanngitsoq 1" : `Oqariartuutit atuarneqarsimanngitsut ${n}`
String _daGroupChatUnread(Object? a0) => todoMessage('cGroupHeader.groupChatUnread', [a0]);
String _enGroupChatUnread(Object? a0) => todoMessage('cGroupHeader.groupChatUnread', [a0]);
String _klGroupChatUnread(Object? a0) => todoMessage('cGroupHeader.groupChatUnread', [a0]);

// ---- cGroupHeader.seeAllMembers ----
// da (upstream, compiled): (more) => `${more} \u2014 se alle medlemmer`
// en (upstream, compiled): (more) => `${more} \u2014 see all members`
// kl (upstream, compiled): (more) => `${more} \u2014 ilaasortat tamaasa takukkit`
String _daSeeAllMembers(Object? a0) => todoMessage('cGroupHeader.seeAllMembers', [a0]);
String _enSeeAllMembers(Object? a0) => todoMessage('cGroupHeader.seeAllMembers', [a0]);
String _klSeeAllMembers(Object? a0) => todoMessage('cGroupHeader.seeAllMembers', [a0]);

// ---- cGroupHeader.waiting ----
// da (upstream, compiled): (n) => `${n} venter`
// en (upstream, compiled): (n) => `${n} waiting`
// kl (upstream, compiled): (n) => `Utaqqisut ${n}`
String _daWaiting(Object? a0) => todoMessage('cGroupHeader.waiting', [a0]);
String _enWaiting(Object? a0) => todoMessage('cGroupHeader.waiting', [a0]);
String _klWaiting(Object? a0) => todoMessage('cGroupHeader.waiting', [a0]);

// ---- cGroupHeader.withdrawBody ----
// da (upstream, compiled): (group) => `Din anmodning om at blive medlem af ${group} bliver slettet, og administratorerne ser den ikke l\xE6ngere. Du kan altid anmode igen.`
// en (upstream, compiled): (group) => `Your request to join ${group} will be deleted, and the admins won't see it any more. You can always ask again.`
// kl (upstream, compiled): (group) => `${group}: ilaasortanngornissamut qinnuteqaatit peerneqassaaq, aqutsisullu takujunnaassavaat. Qinnuteqaqqissinnaajuarputit.`
String _daWithdrawBody(Object? a0) => todoMessage('cGroupHeader.withdrawBody', [a0]);
String _enWithdrawBody(Object? a0) => todoMessage('cGroupHeader.withdrawBody', [a0]);
String _klWithdrawBody(Object? a0) => todoMessage('cGroupHeader.withdrawBody', [a0]);

// ---- cGroupHeader.leaveBody ----
// da (upstream, compiled): (group) => `Du vil ikke l\xE6ngere v\xE6re medlem af ${group}, og du kan ikke skrive i gruppen. Du kan bede om at blive medlem igen senere.`
// en (upstream, compiled): (group) => `You'll no longer be a member of ${group}, and you won't be able to post in the group. You can ask to join again later.`
// kl (upstream, compiled): (group) => `${group}: ilaasortaajunnaassaatit, eqimattanilu allassinnaajunnaassaatit. Kingusinnerusukkut ilaasortanngoqqinnissamut qinnuteqarsinnaavutit.`
String _daLeaveBody(Object? a0) => todoMessage('cGroupHeader.leaveBody', [a0]);
String _enLeaveBody(Object? a0) => todoMessage('cGroupHeader.leaveBody', [a0]);
String _klLeaveBody(Object? a0) => todoMessage('cGroupHeader.leaveBody', [a0]);
