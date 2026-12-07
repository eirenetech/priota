// HAND-WRITTEN Dart ports of the function messages in dmInvite.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dm_invite.dart';

typedef DmInviteJoinCountFn = String Function(Object? a0);
typedef DmInviteRemovePersonFn = String Function(Object? a0);
typedef DmInviteRemoveTitleFn = String Function(Object? a0);
typedef DmInviteRemoveBodyFn = String Function(Object? a0);
typedef DmInviteLinkStartsNewChatFn = String Function(Object? a0);
typedef DmInviteTheGroupChatFn = String Function(Object? a0);
typedef DmInviteInvitedToChatFn = String Function(Object? a0, Object? a1);
typedef DmInvitePeopleInFn = String Function(Object? a0);
typedef DmInviteWithdrawConversationFn = String Function(Object? a0);
typedef DmInviteSignupKeptConversationsFn = String Function(Object? a0, Object? a1);

// ---- dmInvite.joinCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 er kommet med via linket." : `${n} er kommet med via linket.`
// en (upstream, compiled): (n) => n === 1 ? "1 person has joined through the link." : `${n} people have joined through the link.`
// kl (upstream, compiled): (n) => n === 1 ? "1 er kommet med via linket." : `${n} er kommet med via linket.`
String _daJoinCount(Object? a0) => todoMessage('dmInvite.joinCount', [a0]);
String _enJoinCount(Object? a0) => todoMessage('dmInvite.joinCount', [a0]);
String _klJoinCount(Object? a0) => todoMessage('dmInvite.joinCount', [a0]);

// ---- dmInvite.removePerson ----
// da (upstream, compiled): (name) => `Fjern fra samtalen: ${name}`
// en (upstream, compiled): (name) => `Remove from the conversation: ${name}`
// kl (upstream, compiled): (name) => `Fjern fra samtalen: ${name}`
String _daRemovePerson(Object? a0) => todoMessage('dmInvite.removePerson', [a0]);
String _enRemovePerson(Object? a0) => todoMessage('dmInvite.removePerson', [a0]);
String _klRemovePerson(Object? a0) => todoMessage('dmInvite.removePerson', [a0]);

// ---- dmInvite.removeTitle ----
// da (upstream, compiled): (name) => `Vil du fjerne ${name} fra samtalen?`
// en (upstream, compiled): (name) => `Remove ${name} from the conversation?`
// kl (upstream, compiled): (name) => `Vil du fjerne ${name} fra samtalen?`
String _daRemoveTitle(Object? a0) => todoMessage('dmInvite.removeTitle', [a0]);
String _enRemoveTitle(Object? a0) => todoMessage('dmInvite.removeTitle', [a0]);
String _klRemoveTitle(Object? a0) => todoMessage('dmInvite.removeTitle', [a0]);

// ---- dmInvite.removeBody ----
// da (upstream, compiled): (name) => `Alle i samtalen kan se, at du har fjernet ${name}. ${name} kan ikke komme tilbage via invitationslinket, men kan blive tilf\xF8jet igen.`
// en (upstream, compiled): (name) => `Everyone in the conversation can see that you removed ${name}. ${name} cannot come back through the invitation link, but can be added again.`
// kl (upstream, compiled): (name) => `Alle i samtalen kan se, at du har fjernet ${name}. ${name} kan ikke komme tilbage via invitationslinket, men kan blive tilf\xF8jet igen.`
String _daRemoveBody(Object? a0) => todoMessage('dmInvite.removeBody', [a0]);
String _enRemoveBody(Object? a0) => todoMessage('dmInvite.removeBody', [a0]);
String _klRemoveBody(Object? a0) => todoMessage('dmInvite.removeBody', [a0]);

// ---- dmInvite.linkStartsNewChat ----
// da (upstream, compiled): (name) => `Et link starter en ny gruppesamtale med dig og ${name}. Din samtale med ${name} forbliver privat.`
// en (upstream, compiled): (name) => `A link starts a new group chat with you and ${name}. Your chat with ${name} stays private.`
// kl (upstream, compiled): (name) => `Et link starter en ny gruppesamtale med dig og ${name}. Din samtale med ${name} forbliver privat.`
String _daLinkStartsNewChat(Object? a0) => todoMessage('dmInvite.linkStartsNewChat', [a0]);
String _enLinkStartsNewChat(Object? a0) => todoMessage('dmInvite.linkStartsNewChat', [a0]);
String _klLinkStartsNewChat(Object? a0) => todoMessage('dmInvite.linkStartsNewChat', [a0]);

// ---- dmInvite.theGroupChat ----
// da (upstream, compiled): (name) => `gruppesamtalen ${name}`
// en (upstream, compiled): (name) => `the group conversation ${name}`
// kl (upstream, compiled): (name) => `gruppesamtalen ${name}`
String _daTheGroupChat(Object? a0) => todoMessage('dmInvite.theGroupChat', [a0]);
String _enTheGroupChat(Object? a0) => todoMessage('dmInvite.theGroupChat', [a0]);
String _klTheGroupChat(Object? a0) => todoMessage('dmInvite.theGroupChat', [a0]);

// ---- dmInvite.invitedToChat ----
// da (upstream, compiled): (inviter, chat) => `${inviter ? `${inviter} har inviteret dig` : "Du er inviteret"} til ${chat ? `gruppesamtalen ${chat}` : "en gruppesamtale"}`
// en (upstream, compiled): (inviter, chat) => `${inviter ? `${inviter} has invited you` : "You're invited"} to ${chat ? `the group conversation ${chat}` : "a group conversation"}`
// kl (upstream, compiled): (inviter, chat) => `${inviter ? `${inviter} har inviteret dig` : "Du er inviteret"} til ${chat ? `gruppesamtalen ${chat}` : "en gruppesamtale"}`
String _daInvitedToChat(Object? a0, Object? a1) => todoMessage('dmInvite.invitedToChat', [a0, a1]);
String _enInvitedToChat(Object? a0, Object? a1) => todoMessage('dmInvite.invitedToChat', [a0, a1]);
String _klInvitedToChat(Object? a0, Object? a1) => todoMessage('dmInvite.invitedToChat', [a0, a1]);

// ---- dmInvite.peopleIn ----
// da (upstream, compiled): (n) => n === 1 ? "1 person er med i samtalen." : `${n} personer er med i samtalen.`
// en (upstream, compiled): (n) => n === 1 ? "1 person is in the conversation." : `${n} people are in the conversation.`
// kl (upstream, compiled): (n) => n === 1 ? "1 person er med i samtalen." : `${n} personer er med i samtalen.`
String _daPeopleIn(Object? a0) => todoMessage('dmInvite.peopleIn', [a0]);
String _enPeopleIn(Object? a0) => todoMessage('dmInvite.peopleIn', [a0]);
String _klPeopleIn(Object? a0) => todoMessage('dmInvite.peopleIn', [a0]);

// ---- dmInvite.withdrawConversation ----
// da (upstream, compiled): (chat) => `Fortryd, at du vil med i ${chat}`
// en (upstream, compiled): (chat) => `Undo joining ${chat}`
// kl (upstream, compiled): (chat) => `Fortryd, at du vil med i ${chat}`
String _daWithdrawConversation(Object? a0) => todoMessage('dmInvite.withdrawConversation', [a0]);
String _enWithdrawConversation(Object? a0) => todoMessage('dmInvite.withdrawConversation', [a0]);
String _klWithdrawConversation(Object? a0) => todoMessage('dmInvite.withdrawConversation', [a0]);

// ---- dmInvite.signupKeptConversations ----
// da (upstream, compiled): (chats, n) => `${chats} venter p\xE5 dig. Du kommer med i ${n === 1 ? "samtalen" : "samtalerne"}, s\xE5 snart du er verificeret.`
// en (upstream, compiled): (chats, n) => n === 1 ? `${chats} is waiting for you. You join the conversation as soon as you're verified.` : `${chats} are waiting for you. You join the conversations as soon as you're verified.`
// kl (upstream, compiled): (chats, n) => `${chats} venter p\xE5 dig. Du kommer med i ${n === 1 ? "samtalen" : "samtalerne"}, s\xE5 snart du er verificeret.`
String _daSignupKeptConversations(Object? a0, Object? a1) => todoMessage('dmInvite.signupKeptConversations', [a0, a1]);
String _enSignupKeptConversations(Object? a0, Object? a1) => todoMessage('dmInvite.signupKeptConversations', [a0, a1]);
String _klSignupKeptConversations(Object? a0, Object? a1) => todoMessage('dmInvite.signupKeptConversations', [a0, a1]);
