// HAND-WRITTEN Dart ports of the function messages in dms.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms.dart';

typedef DmsConversationWithFn = String Function(String names);
typedef DmsYourselfFn = String Function(String name);
typedef DmsNewMessagesArrivedFn = String Function(num n);
typedef DmsMessageHitsFn = String Function(num n, bool more);
typedef DmsConversationCountFn = String Function(num n, bool more);
typedef DmsMineExcerptFn = RichMsg Function(RichSpan excerpt);

/// [kind] is `image`, `video`, `audio` or `file`.
typedef DmsAttachmentKindFn = String Function(String kind);
typedef DmsBlockedPeopleFn = String Function(num listed, bool more);
typedef DmsParticipantCountFn = String Function(num n);

/// [group] is the group's name as shown (a link); [name] the same name as
/// text, for the Greenlandic ending.
typedef DmsGroupChatForFn = RichMsg Function(RichSpan group, String name);
typedef DmsAndMoreMembersFn = String Function(num n);
typedef DmsParticipantsAndYouFn = String Function(String names);
typedef DmsTenureDaysFn = String Function(num n);
typedef DmsTenureWeeksFn = String Function(num n);
typedef DmsTenureMonthsFn = String Function(num n);
typedef DmsTenureYearsFn = String Function(num years, num months);

/// What goes before item [i] of [n] in a list of names.
typedef DmsListSeparatorFn = String Function(num i, num n);
typedef DmsBothMembersOfGroupFn = String Function(String group);
typedef DmsRequestFromFn = RichMsg Function(RichSpan name, bool isGroup);
typedef DmsMoreWaitingFn = String Function(num n);
typedef DmsRequestNotToldFn = String Function(String firstName);
typedef DmsReplyingToFn = String Function(String name);
typedef DmsRepliedYouToFn = String Function(String to);
typedef DmsRepliedToYouFn = String Function(String from);
typedef DmsRepliedToFn = String Function(String from, String to);
typedef DmsRepliedSelfFn = String Function(String from);
typedef DmsRepliedGoneFn = String Function(String from);
typedef DmsQuoteLabelFn = String Function(String to, String text);
typedef DmsQuoteLabelYouFn = String Function(String text);

// ---- dms.conversationWith ----
String _daConversationWith(String names) => 'Beskeder — $names';
String _enConversationWith(String names) => 'Messages — $names';
String _klConversationWith(String names) => 'Oqariartuutit — $names';

// ---- dms.yourself ----
String _daYourself(String name) => '$name (dig)';
String _enYourself(String name) => '$name (you)';
String _klYourself(String name) => '$name (illit)';

// ---- dms.newMessagesArrived ----
String _daNewMessagesArrived(num n) =>
    n == 1 ? '1 ny besked' : '$n nye beskeder';
String _enNewMessagesArrived(num n) =>
    n == 1 ? '1 new message' : '$n new messages';
String _klNewMessagesArrived(num n) =>
    n == 1 ? 'Oqariartuut nutaaq 1' : 'Oqariartuutit nutaat $n';

// ---- dms.messageHits ----
String _daMessageHits(num n, bool more) =>
    more ? 'Over $n beskeder' : (n == 1 ? '1 besked' : '$n beskeder');
String _enMessageHits(num n, bool more) =>
    more ? 'More than $n messages' : (n == 1 ? '1 message' : '$n messages');
String _klMessageHits(num n, bool more) => more
    ? 'Oqariartuutit $n sinnerlugit'
    : (n == 1 ? 'Oqariartuut 1' : 'Oqariartuutit $n');

// ---- dms.conversationCount ----
String _daConversationCount(num n, bool more) =>
    more ? 'Over $n samtaler' : (n == 1 ? '1 samtale' : '$n samtaler');
String _enConversationCount(num n, bool more) => more
    ? 'More than $n conversations'
    : (n == 1 ? '1 conversation' : '$n conversations');
String _klConversationCount(num n, bool more) => more
    ? 'Oqaloqatigiinnerit $n sinnerlugit'
    : (n == 1 ? 'Oqaloqatigiinneq 1' : 'Oqaloqatigiinnerit $n');

// ---- dms.mineExcerpt ----
RichMsg _daMineExcerpt(RichSpan excerpt) =>
    RichMsg([const RichSpan.text('Du: '), excerpt]);
RichMsg _enMineExcerpt(RichSpan excerpt) =>
    RichMsg([const RichSpan.text('You: '), excerpt]);
RichMsg _klMineExcerpt(RichSpan excerpt) =>
    RichMsg([const RichSpan.text('Illit: '), excerpt]);

// ---- dms.attachmentKind ----
String _daAttachmentKind(String kind) =>
    const {
      'image': 'Billede',
      'video': 'Video',
      'audio': 'Lyd',
      'file': 'Fil',
    }[kind] ??
    kind;
String _enAttachmentKind(String kind) =>
    const {
      'image': 'Image',
      'video': 'Video',
      'audio': 'Audio',
      'file': 'File',
    }[kind] ??
    kind;
String _klAttachmentKind(String kind) =>
    const {
      'image': 'Asseq',
      'video': 'Video',
      'audio': 'Nipi',
      'file': 'Fili',
    }[kind] ??
    kind;

// ---- dms.blockedPeople ----
String _daBlockedPeople(num listed, bool more) =>
    'Blokerede personer ($listed${more ? '+' : ''})';
String _enBlockedPeople(num listed, bool more) =>
    'Blocked people ($listed${more ? '+' : ''})';
String _klBlockedPeople(num listed, bool more) =>
    'Inuit assersorneqarsimasut ($listed${more ? '+' : ''})';

// ---- dms.participantCount ----
String _daParticipantCount(num n) => n == 1 ? '1 deltager' : '$n deltagere';
String _enParticipantCount(num n) =>
    n == 1 ? '1 participant' : '$n participants';
String _klParticipantCount(num n) => n == 1 ? 'Peqataasoq 1' : 'Peqataasut $n';

// ---- dms.groupChatFor ----
RichMsg _daGroupChatFor(RichSpan group, String name) =>
    RichMsg([const RichSpan.text('Gruppechat for alle medlemmer af '), group]);
RichMsg _enGroupChatFor(RichSpan group, String name) =>
    RichMsg([const RichSpan.text('Group chat for every member of '), group]);
RichMsg _klGroupChatFor(RichSpan group, String name) => RichMsg([
  const RichSpan.text('Eqimattatut oqaloqatigiinneq '),
  group,
  RichSpan.text(
    '${klCase(name, '-p', '-ip').substring(name.length)} ilaasortaanut tamanut',
  ),
]);

// ---- dms.andMoreMembers ----
String _daAndMoreMembers(num n) =>
    'og $n ${n == 1 ? 'medlem' : 'medlemmer'} mere — se alle';
String _enAndMoreMembers(num n) =>
    'and $n more ${n == 1 ? 'member' : 'members'} — see all';
String _klAndMoreMembers(num n) =>
    'aammalu ${n == 1 ? 'ilaasortaq alla' : 'ilaasortat $n allat'} — tamaasa takukkit';

// ---- dms.participantsAndYou ----
String _daParticipantsAndYou(String names) => 'Deltagere: $names og dig';
String _enParticipantsAndYou(String names) => 'Participants: $names and you';
String _klParticipantsAndYou(String names) => 'Peqataasut: $names aamma illit';

// ---- dms.tenureDays ----
String _daTenureDays(num n) => 'Medlem i $n ${n == 1 ? 'dag' : 'dage'}';
String _enTenureDays(num n) => 'Member for $n ${n == 1 ? 'day' : 'days'}';
String _klTenureDays(num n) =>
    n == 1 ? 'Ullormi ataatsimi ilaasortaavoq' : 'Ulluni $n-ni ilaasortaavoq';

// ---- dms.tenureWeeks ----
String _daTenureWeeks(num n) => 'Medlem i $n ${n == 1 ? 'uge' : 'uger'}';
String _enTenureWeeks(num n) => 'Member for $n ${n == 1 ? 'week' : 'weeks'}';
String _klTenureWeeks(num n) => n == 1
    ? 'Sapaatip akunnerani ataatsimi ilaasortaavoq'
    : 'Sapaatip akunnerini $n-ni ilaasortaavoq';

// ---- dms.tenureMonths ----
String _daTenureMonths(num n) => 'Medlem i $n måneder';
String _enTenureMonths(num n) => 'Member for $n months';
String _klTenureMonths(num n) => 'Qaammatini $n-ni ilaasortaavoq';

// ---- dms.tenureYears ----
String _daTenureYears(num years, num months) => months == 0
    ? 'Medlem i $years år'
    : 'Medlem i $years år og $months ${months == 1 ? 'måned' : 'måneder'}';

String _enTenureYears(num years, num months) {
  final y = '$years ${years == 1 ? 'year' : 'years'}';
  return months == 0
      ? 'Member for $y'
      : 'Member for $y and $months ${months == 1 ? 'month' : 'months'}';
}

String _klTenureYears(num years, num months) {
  final y = years == 1 ? 'Ukioq ataaseq' : 'Ukiut ${klNum(years, '-t', '-it')}';
  return months == 0
      ? '$y ilaasortaavoq'
      : '$y ${months == 1 ? 'qaammallu ataaseq' : 'qaammatillu ${klNum(months, '-t', '-it')}'} ilaasortaavoq';
}

// ---- dms.listSeparator ----
String _daListSeparator(num i, num n) =>
    i == 0 ? '' : (i == n - 1 ? ' og ' : ', ');
String _enListSeparator(num i, num n) =>
    i == 0 ? '' : (i == n - 1 ? ' and ' : ', ');
String _klListSeparator(num i, num n) =>
    i == 0 ? '' : (i == n - 1 ? ' aamma ' : ', ');

// ---- dms.bothMembersOfGroup ----
String _daBothMembersOfGroup(String group) => 'I er begge medlemmer af $group';
String _enBothMembersOfGroup(String group) => "You're both members of $group";
String _klBothMembersOfGroup(String group) =>
    '$group: marluullusi ilaasortaavusi';

// ---- dms.requestFrom ----
RichMsg _daRequestFrom(RichSpan name, bool isGroup) => RichMsg([
  name,
  RichSpan.text(
    ' ${isGroup ? 'vil starte en gruppesamtale med dig' : 'har sendt dig en besked'}',
  ),
]);
RichMsg _enRequestFrom(RichSpan name, bool isGroup) => RichMsg([
  name,
  RichSpan.text(
    ' ${isGroup ? 'wants to start a group conversation with you' : 'has sent you a message'}',
  ),
]);
RichMsg _klRequestFrom(RichSpan name, bool isGroup) => RichMsg([
  name,
  RichSpan.text(
    ' ${isGroup ? 'eqimattami oqaloqatiginiarpaatit' : 'oqariartuummik nassissimavaatit'}',
  ),
]);

// ---- dms.moreWaiting ----
String _daMoreWaiting(num n) =>
    '+$n ${n == 1 ? 'besked mere' : 'beskeder mere'} venter';
String _enMoreWaiting(num n) =>
    '+$n more ${n == 1 ? 'message' : 'messages'} waiting';
String _klMoreWaiting(num n) =>
    n == 1 ? '+1 oqariartuut utaqqivoq' : '+$n oqariartuutit utaqqipput';

// ---- dms.requestNotTold ----
String _daRequestNotTold(String firstName) =>
    'Hverken en accept eller et afvis giver $firstName besked om, hvad du valgte. Afviser du, forsvinder samtalen for altid.';
String _enRequestNotTold(String firstName) =>
    "$firstName won't be told whether you accept or decline. If you decline, the conversation is gone for good.";
String _klRequestNotTold(String firstName) =>
    'Akuerigukku itigartikkukkuluunniit $firstName sumik toqqaasimanerit nalunaarfigineqassanngilaq. Itigartikkukku oqaloqatigiinneq peerluinnassaaq.';

// ---- dms.replyingTo ----
String _daReplyingTo(String name) => 'Svarer $name';
String _enReplyingTo(String name) => 'Replying to $name';
String _klReplyingTo(String name) => 'Akineqartoq: $name';

// ---- dms.repliedYouTo ----
String _daRepliedYouTo(String to) => 'Du svarede $to';
String _enRepliedYouTo(String to) => 'You replied to $to';
String _klRepliedYouTo(String to) => '$to akivat';

// ---- dms.repliedToYou ----
String _daRepliedToYou(String from) => '$from svarede dig';
String _enRepliedToYou(String from) => '$from replied to you';
String _klRepliedToYou(String from) => '$from-p akivaatit';

// ---- dms.repliedTo ----
String _daRepliedTo(String from, String to) => '$from svarede $to';
String _enRepliedTo(String from, String to) => '$from replied to $to';
String _klRepliedTo(String from, String to) => '$from-p $to akivaa';

// ---- dms.repliedSelf ----
String _daRepliedSelf(String from) => '$from svarede sig selv';
String _enRepliedSelf(String from) => '$from replied to themselves';
String _klRepliedSelf(String from) => '$from imminut akivoq';

// ---- dms.repliedGone ----
String _daRepliedGone(String from) => '$from svarede på en besked';
String _enRepliedGone(String from) => '$from replied to a message';
String _klRepliedGone(String from) => '$from-p oqariartuut akivaa';

// ---- dms.quoteLabel ----
String _daQuoteLabel(String to, String text) => 'Svar til $to: $text';
String _enQuoteLabel(String to, String text) => 'Reply to $to: $text';
String _klQuoteLabel(String to, String text) => 'Akissut, $to: $text';

// ---- dms.quoteLabelYou ----
String _daQuoteLabelYou(String text) => 'Svar til dig: $text';
String _enQuoteLabelYou(String text) => 'Reply to you: $text';
String _klQuoteLabelYou(String text) => 'Akissut, illit: $text';
