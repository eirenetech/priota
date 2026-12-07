// HAND-WRITTEN Dart ports of the function messages in dmInvite.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dm_invite.dart';

typedef DmInviteJoinCountFn = String Function(num n);
typedef DmInviteRemovePersonFn = String Function(String name);
typedef DmInviteRemoveTitleFn = String Function(String name);
typedef DmInviteRemoveBodyFn = String Function(String name);
typedef DmInviteLinkStartsNewChatFn = String Function(String name);
typedef DmInviteTheGroupChatFn = String Function(String name);
typedef DmInviteInvitedToChatFn = String Function(
  String? inviter,
  String? chat,
);
typedef DmInvitePeopleInFn = String Function(num n);
typedef DmInviteWithdrawConversationFn = String Function(String chat);

/// [chats] is the conversations' names joined for display; [n] how many.
typedef DmInviteSignupKeptConversationsFn = String Function(
  String chats,
  num n,
);

bool _has(String? s) => s != null && s.isNotEmpty;

// ---- dmInvite.joinCount ----
String _daJoinCount(num n) =>
    n == 1 ? '1 er kommet med via linket.' : '$n er kommet med via linket.';
String _enJoinCount(num n) => n == 1
    ? '1 person has joined through the link.'
    : '$n people have joined through the link.';
String _klJoinCount(num n) => n == 1
    ? 'Inuk 1 linki atorlugu peqataalerpoq.'
    : 'Inuit $n linki atorlugu peqataalerput.';

// ---- dmInvite.removePerson ----
String _daRemovePerson(String name) => 'Fjern fra samtalen: $name';
String _enRemovePerson(String name) => 'Remove from the conversation: $name';
String _klRemovePerson(String name) => 'Oqaloqatigiinnermit peeruk: $name';

// ---- dmInvite.removeTitle ----
String _daRemoveTitle(String name) => 'Vil du fjerne $name fra samtalen?';
String _enRemoveTitle(String name) => 'Remove $name from the conversation?';
String _klRemoveTitle(String name) => '$name oqaloqatigiinnermit peerniarpiuk?';

// ---- dmInvite.removeBody ----
String _daRemoveBody(String name) =>
    'Alle i samtalen kan se, at du har fjernet $name. $name kan ikke komme tilbage via invitationslinket, men kan blive tilføjet igen.';
String _enRemoveBody(String name) =>
    'Everyone in the conversation can see that you removed $name. $name cannot come back through the invitation link, but can be added again.';
String _klRemoveBody(String name) =>
    'Oqaloqatigiinnermi tamarmik takusinnaavaat $name peerit. $name qaaqqusissummut linki atorlugu uteqqissinnaanngilaq, ilanngunneqaqqissinnaavorli.';

// ---- dmInvite.linkStartsNewChat ----
String _daLinkStartsNewChat(String name) =>
    'Et link starter en ny gruppesamtale med dig og $name. Din samtale med $name forbliver privat.';
String _enLinkStartsNewChat(String name) =>
    'A link starts a new group chat with you and $name. Your chat with $name stays private.';
String _klLinkStartsNewChat(String name) =>
    'Linkip eqimattatut oqaloqatigiinneq nutaaq illit $name-lu peqatigalusi aallartippaa. $name-mik oqaloqatiginninnerit namminerisamik pigiinnarpat.';

// ---- dmInvite.theGroupChat ----
String _daTheGroupChat(String name) => 'gruppesamtalen $name';
String _enTheGroupChat(String name) => 'the group conversation $name';
String _klTheGroupChat(String name) => 'gruppesamtalen $name';

// ---- dmInvite.invitedToChat ----
String _daInvitedToChat(String? inviter, String? chat) =>
    '${_has(inviter) ? '$inviter har inviteret dig' : 'Du er inviteret'} til ${_has(chat) ? 'gruppesamtalen $chat' : 'en gruppesamtale'}';
String _enInvitedToChat(String? inviter, String? chat) =>
    "${_has(inviter) ? '$inviter has invited you' : "You're invited"} to ${_has(chat) ? 'the group conversation $chat' : 'a group conversation'}";
String _klInvitedToChat(String? inviter, String? chat) =>
    '${_has(inviter) ? '${klCase(inviter!, '-p', '-ip')} qaaqquaatit' : 'Qaaqquneqarputit'}: ${chat ?? 'eqimattatut oqaloqatigiinneq'}';

// ---- dmInvite.peopleIn ----
String _daPeopleIn(num n) =>
    n == 1 ? '1 person er med i samtalen.' : '$n personer er med i samtalen.';
String _enPeopleIn(num n) => n == 1
    ? '1 person is in the conversation.'
    : '$n people are in the conversation.';
String _klPeopleIn(num n) => n == 1
    ? 'Inuk 1 oqaloqatigiinnermi peqataavoq.'
    : 'Inuit $n oqaloqatigiinnermi peqataapput.';

// ---- dmInvite.withdrawConversation ----
String _daWithdrawConversation(String chat) => 'Fortryd, at du vil med i $chat';
String _enWithdrawConversation(String chat) => 'Undo joining $chat';
String _klWithdrawConversation(String chat) =>
    'Peqqissimigit: $chat, peqataarusunnerit';

// ---- dmInvite.signupKeptConversations ----
String _daSignupKeptConversations(String chats, num n) =>
    '$chats venter på dig. Du kommer med i ${n == 1 ? 'samtalen' : 'samtalerne'}, så snart du er verificeret.';
String _enSignupKeptConversations(String chats, num n) => n == 1
    ? "$chats is waiting for you. You join the conversation as soon as you're verified."
    : "$chats are waiting for you. You join the conversations as soon as you're verified.";
String _klSignupKeptConversations(String chats, num n) =>
    '$chats: utaqqineqarputit. Uppernarsarneqariaruit ${n == 1 ? 'oqaloqatigiinnermut' : 'oqaloqatigiinnernut'} peqataalissaatit.';
