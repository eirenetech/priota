// HAND-WRITTEN Dart ports of the function messages in dms.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'dms.dart';

typedef DmsConversationWithFn = String Function(Object? a0);
typedef DmsYourselfFn = String Function(Object? a0);
typedef DmsNewMessagesArrivedFn = String Function(Object? a0);
typedef DmsMessageHitsFn = String Function(Object? a0, Object? a1);
typedef DmsConversationCountFn = String Function(Object? a0, Object? a1);
typedef DmsMineExcerptFn = String Function(Object? a0);
typedef DmsAttachmentKindFn = String Function(Object? a0);
typedef DmsBlockedPeopleFn = String Function(Object? a0, Object? a1);
typedef DmsParticipantCountFn = String Function(Object? a0);
typedef DmsGroupChatForFn = String Function(Object? a0, Object? a1);
typedef DmsAndMoreMembersFn = String Function(Object? a0);
typedef DmsParticipantsAndYouFn = String Function(Object? a0);
typedef DmsTenureDaysFn = String Function(Object? a0);
typedef DmsTenureWeeksFn = String Function(Object? a0);
typedef DmsTenureMonthsFn = String Function(Object? a0);
typedef DmsTenureYearsFn = String Function(Object? a0, Object? a1);
typedef DmsListSeparatorFn = String Function(Object? a0, Object? a1);
typedef DmsBothMembersOfGroupFn = String Function(Object? a0);
typedef DmsRequestFromFn = String Function(Object? a0, Object? a1);
typedef DmsMoreWaitingFn = String Function(Object? a0);
typedef DmsRequestNotToldFn = String Function(Object? a0);
typedef DmsReplyingToFn = String Function(Object? a0);
typedef DmsRepliedYouToFn = String Function(Object? a0);
typedef DmsRepliedToYouFn = String Function(Object? a0);
typedef DmsRepliedToFn = String Function(Object? a0, Object? a1);
typedef DmsRepliedSelfFn = String Function(Object? a0);
typedef DmsRepliedGoneFn = String Function(Object? a0);
typedef DmsQuoteLabelFn = String Function(Object? a0, Object? a1);
typedef DmsQuoteLabelYouFn = String Function(Object? a0);

// ---- dms.conversationWith ----
// da (upstream, compiled): (names) => `Beskeder \u2014 ${names}`
// en (upstream, compiled): (names) => `Messages \u2014 ${names}`
// kl (upstream, compiled): (names) => `Oqariartuutit \u2014 ${names}`
String _daConversationWith(Object? a0) => todoMessage('dms.conversationWith', [a0]);
String _enConversationWith(Object? a0) => todoMessage('dms.conversationWith', [a0]);
String _klConversationWith(Object? a0) => todoMessage('dms.conversationWith', [a0]);

// ---- dms.yourself ----
// da (upstream, compiled): (name) => `${name} (dig)`
// en (upstream, compiled): (name) => `${name} (you)`
// kl (upstream, compiled): (name) => `${name} (illit)`
String _daYourself(Object? a0) => todoMessage('dms.yourself', [a0]);
String _enYourself(Object? a0) => todoMessage('dms.yourself', [a0]);
String _klYourself(Object? a0) => todoMessage('dms.yourself', [a0]);

// ---- dms.newMessagesArrived ----
// da (upstream, compiled): (n) => n === 1 ? "1 ny besked" : `${n} nye beskeder`
// en (upstream, compiled): (n) => n === 1 ? "1 new message" : `${n} new messages`
// kl (upstream, compiled): (n) => n === 1 ? "Oqariartuut nutaaq 1" : `Oqariartuutit nutaat ${n}`
String _daNewMessagesArrived(Object? a0) => todoMessage('dms.newMessagesArrived', [a0]);
String _enNewMessagesArrived(Object? a0) => todoMessage('dms.newMessagesArrived', [a0]);
String _klNewMessagesArrived(Object? a0) => todoMessage('dms.newMessagesArrived', [a0]);

// ---- dms.messageHits ----
// da (upstream, compiled): (n, more) => more ? `Over ${n} beskeder` : n === 1 ? "1 besked" : `${n} beskeder`
// en (upstream, compiled): (n, more) => more ? `More than ${n} messages` : n === 1 ? "1 message" : `${n} messages`
// kl (upstream, compiled): (n, more) => more ? `Over ${n} beskeder` : n === 1 ? "1 besked" : `${n} beskeder`
String _daMessageHits(Object? a0, Object? a1) => todoMessage('dms.messageHits', [a0, a1]);
String _enMessageHits(Object? a0, Object? a1) => todoMessage('dms.messageHits', [a0, a1]);
String _klMessageHits(Object? a0, Object? a1) => todoMessage('dms.messageHits', [a0, a1]);

// ---- dms.conversationCount ----
// da (upstream, compiled): (n, more) => more ? `Over ${n} samtaler` : n === 1 ? "1 samtale" : `${n} samtaler`
// en (upstream, compiled): (n, more) => more ? `More than ${n} conversations` : n === 1 ? "1 conversation" : `${n} conversations`
// kl (upstream, compiled): (n, more) => more ? `Oqaloqatigiinnerit ${n} sinnerlugit` : n === 1 ? "Oqaloqatigiinneq 1" : `Oqaloqatigiinnerit ${n}`
String _daConversationCount(Object? a0, Object? a1) => todoMessage('dms.conversationCount', [a0, a1]);
String _enConversationCount(Object? a0, Object? a1) => todoMessage('dms.conversationCount', [a0, a1]);
String _klConversationCount(Object? a0, Object? a1) => todoMessage('dms.conversationCount', [a0, a1]);

// ---- dms.mineExcerpt ----
// da (upstream, compiled): (excerpt) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du: ", excerpt ] })
// en (upstream, compiled): (excerpt) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You: ", excerpt ] })
// kl (upstream, compiled): (excerpt) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Illit: ", excerpt ] })
String _daMineExcerpt(Object? a0) => todoMessage('dms.mineExcerpt', [a0]);
String _enMineExcerpt(Object? a0) => todoMessage('dms.mineExcerpt', [a0]);
String _klMineExcerpt(Object? a0) => todoMessage('dms.mineExcerpt', [a0]);

// ---- dms.attachmentKind ----
// da (upstream, compiled): (kind) => ({ image: "Billede", video: "Video", audio: "Lyd", file: "Fil" })[kind]
// en (upstream, compiled): (kind) => ({ image: "Image", video: "Video", audio: "Audio", file: "File" })[kind]
// kl (upstream, compiled): (kind) => ({ image: "Asseq", video: "Video", audio: "Nipi", file: "Fili" })[kind]
String _daAttachmentKind(Object? a0) => todoMessage('dms.attachmentKind', [a0]);
String _enAttachmentKind(Object? a0) => todoMessage('dms.attachmentKind', [a0]);
String _klAttachmentKind(Object? a0) => todoMessage('dms.attachmentKind', [a0]);

// ---- dms.blockedPeople ----
// da (upstream, compiled): (listed, more) => `Blokerede personer (${listed}${more ? "+" : ""})`
// en (upstream, compiled): (listed, more) => `Blocked people (${listed}${more ? "+" : ""})`
// kl (upstream, compiled): (listed, more) => `Inuit assersorneqarsimasut (${listed}${more ? "+" : ""})`
String _daBlockedPeople(Object? a0, Object? a1) => todoMessage('dms.blockedPeople', [a0, a1]);
String _enBlockedPeople(Object? a0, Object? a1) => todoMessage('dms.blockedPeople', [a0, a1]);
String _klBlockedPeople(Object? a0, Object? a1) => todoMessage('dms.blockedPeople', [a0, a1]);

// ---- dms.participantCount ----
// da (upstream, compiled): (n) => n === 1 ? "1 deltager" : `${n} deltagere`
// en (upstream, compiled): (n) => n === 1 ? "1 participant" : `${n} participants`
// kl (upstream, compiled): (n) => n === 1 ? "Peqataasoq 1" : `Peqataasut ${n}`
String _daParticipantCount(Object? a0) => todoMessage('dms.participantCount', [a0]);
String _enParticipantCount(Object? a0) => todoMessage('dms.participantCount', [a0]);
String _klParticipantCount(Object? a0) => todoMessage('dms.participantCount', [a0]);

// ---- dms.groupChatFor ----
// da (upstream, compiled): (group, _name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Gruppechat for alle medlemmer af ", group ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Group chat for every member of ", group ] })
// kl (upstream, compiled): (group, name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattatut oqaloqatigiinneq ", group, klCase(name, "-p", "-ip").slice(name.length), " ilaasortaanut tamanut" ] })
String _daGroupChatFor(Object? a0, Object? a1) => todoMessage('dms.groupChatFor', [a0, a1]);
String _enGroupChatFor(Object? a0, Object? a1) => todoMessage('dms.groupChatFor', [a0, a1]);
String _klGroupChatFor(Object? a0, Object? a1) => todoMessage('dms.groupChatFor', [a0, a1]);

// ---- dms.andMoreMembers ----
// da (upstream, compiled): (n) => `og ${n} ${n === 1 ? "medlem" : "medlemmer"} mere \u2014 se alle`
// en (upstream, compiled): (n) => `and ${n} more ${n === 1 ? "member" : "members"} \u2014 see all`
// kl (upstream, compiled): (n) => `aammalu ${n === 1 ? "ilaasortaq alla" : `ilaasortat ${n} allat`} \u2014 tamaasa takukkit`
String _daAndMoreMembers(Object? a0) => todoMessage('dms.andMoreMembers', [a0]);
String _enAndMoreMembers(Object? a0) => todoMessage('dms.andMoreMembers', [a0]);
String _klAndMoreMembers(Object? a0) => todoMessage('dms.andMoreMembers', [a0]);

// ---- dms.participantsAndYou ----
// da (upstream, compiled): (names) => `Deltagere: ${names} og dig`
// en (upstream, compiled): (names) => `Participants: ${names} and you`
// kl (upstream, compiled): (names) => `Peqataasut: ${names} aamma illit`
String _daParticipantsAndYou(Object? a0) => todoMessage('dms.participantsAndYou', [a0]);
String _enParticipantsAndYou(Object? a0) => todoMessage('dms.participantsAndYou', [a0]);
String _klParticipantsAndYou(Object? a0) => todoMessage('dms.participantsAndYou', [a0]);

// ---- dms.tenureDays ----
// da (upstream, compiled): (n) => `Medlem i ${n} ${n === 1 ? "dag" : "dage"}`
// en (upstream, compiled): (n) => `Member for ${n} ${n === 1 ? "day" : "days"}`
// kl (upstream, compiled): (n) => n === 1 ? "Ullormi ataatsimi ilaasortaavoq" : `Ulluni ${n}-ni ilaasortaavoq`
String _daTenureDays(Object? a0) => todoMessage('dms.tenureDays', [a0]);
String _enTenureDays(Object? a0) => todoMessage('dms.tenureDays', [a0]);
String _klTenureDays(Object? a0) => todoMessage('dms.tenureDays', [a0]);

// ---- dms.tenureWeeks ----
// da (upstream, compiled): (n) => `Medlem i ${n} ${n === 1 ? "uge" : "uger"}`
// en (upstream, compiled): (n) => `Member for ${n} ${n === 1 ? "week" : "weeks"}`
// kl (upstream, compiled): (n) => n === 1 ? "Sapaatip akunnerani ataatsimi ilaasortaavoq" : `Sapaatip akunnerini ${n}-ni ilaasortaavoq`
String _daTenureWeeks(Object? a0) => todoMessage('dms.tenureWeeks', [a0]);
String _enTenureWeeks(Object? a0) => todoMessage('dms.tenureWeeks', [a0]);
String _klTenureWeeks(Object? a0) => todoMessage('dms.tenureWeeks', [a0]);

// ---- dms.tenureMonths ----
// da (upstream, compiled): (n) => `Medlem i ${n} m\xE5neder`
// en (upstream, compiled): (n) => `Member for ${n} months`
// kl (upstream, compiled): (n) => `Qaammatini ${n}-ni ilaasortaavoq`
String _daTenureMonths(Object? a0) => todoMessage('dms.tenureMonths', [a0]);
String _enTenureMonths(Object? a0) => todoMessage('dms.tenureMonths', [a0]);
String _klTenureMonths(Object? a0) => todoMessage('dms.tenureMonths', [a0]);

// ---- dms.tenureYears ----
// da (upstream, compiled): (years, months) => months === 0 ? `Medlem i ${years} \xE5r` : `Medlem i ${years} \xE5r og ${months} ${months === 1 ? "m\xE5ned" : "m\xE5neder"}`
// en (upstream, compiled): (years, months) => { const y = `${years} ${years === 1 ? "year" : "years"}`; return months === 0 ? `Member for ${y}` : `Member for ${y} and ${months} ${months === 1 ? "month" : "months"}`; }
// kl (upstream, compiled): (years, months) => { const y = years === 1 ? "Ukioq ataaseq" : `Ukiut ${klNum(years, "-t", "-it")}`; return months === 0 ? `${y} ilaasortaavoq` : `${y} ${months === 1 ? "qaammallu ataaseq" : `qaammatillu ${klNum(months, "-t", "-it")}`} ilaasortaavoq`; }
String _daTenureYears(Object? a0, Object? a1) => todoMessage('dms.tenureYears', [a0, a1]);
String _enTenureYears(Object? a0, Object? a1) => todoMessage('dms.tenureYears', [a0, a1]);
String _klTenureYears(Object? a0, Object? a1) => todoMessage('dms.tenureYears', [a0, a1]);

// ---- dms.listSeparator ----
// da (upstream, compiled): (i, n) => i === 0 ? "" : i === n - 1 ? " og " : ", "
// en (upstream, compiled): (i, n) => i === 0 ? "" : i === n - 1 ? " and " : ", "
// kl (upstream, compiled): (i, n) => i === 0 ? "" : i === n - 1 ? " aamma " : ", "
String _daListSeparator(Object? a0, Object? a1) => todoMessage('dms.listSeparator', [a0, a1]);
String _enListSeparator(Object? a0, Object? a1) => todoMessage('dms.listSeparator', [a0, a1]);
String _klListSeparator(Object? a0, Object? a1) => todoMessage('dms.listSeparator', [a0, a1]);

// ---- dms.bothMembersOfGroup ----
// da (upstream, compiled): (group) => `I er begge medlemmer af ${group}`
// en (upstream, compiled): (group) => `You're both members of ${group}`
// kl (upstream, compiled): (group) => `${group}: marluullusi ilaasortaavusi`
String _daBothMembersOfGroup(Object? a0) => todoMessage('dms.bothMembersOfGroup', [a0]);
String _enBothMembersOfGroup(Object? a0) => todoMessage('dms.bothMembersOfGroup', [a0]);
String _klBothMembersOfGroup(Object? a0) => todoMessage('dms.bothMembersOfGroup', [a0]);

// ---- dms.requestFrom ----
// da (upstream, compiled): (name, isGroup) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ name, " ", isGroup ? "vil starte en gruppesamtale med dig" : "har sendt dig en besked" ] })
// en (upstream, compiled): (name, isGroup) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ name, " ", isGroup ? "wants to start a group conversation with you" : "has sent you a message" ] })
// kl (upstream, compiled): (name, isGroup) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ name, " ", isGroup ? "eqimattami oqaloqatiginiarpaatit" : "oqariartuummik nassissimavaatit" ] })
String _daRequestFrom(Object? a0, Object? a1) => todoMessage('dms.requestFrom', [a0, a1]);
String _enRequestFrom(Object? a0, Object? a1) => todoMessage('dms.requestFrom', [a0, a1]);
String _klRequestFrom(Object? a0, Object? a1) => todoMessage('dms.requestFrom', [a0, a1]);

// ---- dms.moreWaiting ----
// da (upstream, compiled): (n) => `+${n} ${n === 1 ? "besked mere" : "beskeder mere"} venter`
// en (upstream, compiled): (n) => `+${n} more ${n === 1 ? "message" : "messages"} waiting`
// kl (upstream, compiled): (n) => n === 1 ? "+1 oqariartuut utaqqivoq" : `+${n} oqariartuutit utaqqipput`
String _daMoreWaiting(Object? a0) => todoMessage('dms.moreWaiting', [a0]);
String _enMoreWaiting(Object? a0) => todoMessage('dms.moreWaiting', [a0]);
String _klMoreWaiting(Object? a0) => todoMessage('dms.moreWaiting', [a0]);

// ---- dms.requestNotTold ----
// da (upstream, compiled): (firstName) => `Hverken en accept eller et afvis giver ${firstName} besked om, hvad du valgte. Afviser du, forsvinder samtalen for altid.`
// en (upstream, compiled): (firstName) => `${firstName} won't be told whether you accept or decline. If you decline, the conversation is gone for good.`
// kl (upstream, compiled): (firstName) => `Akuerigukku itigartikkukkuluunniit ${firstName} sumik toqqaasimanerit nalunaarfigineqassanngilaq. Itigartikkukku oqaloqatigiinneq peerluinnassaaq.`
String _daRequestNotTold(Object? a0) => todoMessage('dms.requestNotTold', [a0]);
String _enRequestNotTold(Object? a0) => todoMessage('dms.requestNotTold', [a0]);
String _klRequestNotTold(Object? a0) => todoMessage('dms.requestNotTold', [a0]);

// ---- dms.replyingTo ----
// da (upstream, compiled): (name) => `Svarer ${name}`
// en (upstream, compiled): (name) => `Replying to ${name}`
// kl (upstream, compiled): (name) => `Svarer ${name}`
String _daReplyingTo(Object? a0) => todoMessage('dms.replyingTo', [a0]);
String _enReplyingTo(Object? a0) => todoMessage('dms.replyingTo', [a0]);
String _klReplyingTo(Object? a0) => todoMessage('dms.replyingTo', [a0]);

// ---- dms.repliedYouTo ----
// da (upstream, compiled): (to) => `Du svarede ${to}`
// en (upstream, compiled): (to) => `You replied to ${to}`
// kl (upstream, compiled): (to) => `Du svarede ${to}`
String _daRepliedYouTo(Object? a0) => todoMessage('dms.repliedYouTo', [a0]);
String _enRepliedYouTo(Object? a0) => todoMessage('dms.repliedYouTo', [a0]);
String _klRepliedYouTo(Object? a0) => todoMessage('dms.repliedYouTo', [a0]);

// ---- dms.repliedToYou ----
// da (upstream, compiled): (from) => `${from} svarede dig`
// en (upstream, compiled): (from) => `${from} replied to you`
// kl (upstream, compiled): (from) => `${from} svarede dig`
String _daRepliedToYou(Object? a0) => todoMessage('dms.repliedToYou', [a0]);
String _enRepliedToYou(Object? a0) => todoMessage('dms.repliedToYou', [a0]);
String _klRepliedToYou(Object? a0) => todoMessage('dms.repliedToYou', [a0]);

// ---- dms.repliedTo ----
// da (upstream, compiled): (from, to) => `${from} svarede ${to}`
// en (upstream, compiled): (from, to) => `${from} replied to ${to}`
// kl (upstream, compiled): (from, to) => `${from} svarede ${to}`
String _daRepliedTo(Object? a0, Object? a1) => todoMessage('dms.repliedTo', [a0, a1]);
String _enRepliedTo(Object? a0, Object? a1) => todoMessage('dms.repliedTo', [a0, a1]);
String _klRepliedTo(Object? a0, Object? a1) => todoMessage('dms.repliedTo', [a0, a1]);

// ---- dms.repliedSelf ----
// da (upstream, compiled): (from) => `${from} svarede sig selv`
// en (upstream, compiled): (from) => `${from} replied to themselves`
// kl (upstream, compiled): (from) => `${from} svarede sig selv`
String _daRepliedSelf(Object? a0) => todoMessage('dms.repliedSelf', [a0]);
String _enRepliedSelf(Object? a0) => todoMessage('dms.repliedSelf', [a0]);
String _klRepliedSelf(Object? a0) => todoMessage('dms.repliedSelf', [a0]);

// ---- dms.repliedGone ----
// da (upstream, compiled): (from) => `${from} svarede p\xE5 en besked`
// en (upstream, compiled): (from) => `${from} replied to a message`
// kl (upstream, compiled): (from) => `${from} svarede p\xE5 en besked`
String _daRepliedGone(Object? a0) => todoMessage('dms.repliedGone', [a0]);
String _enRepliedGone(Object? a0) => todoMessage('dms.repliedGone', [a0]);
String _klRepliedGone(Object? a0) => todoMessage('dms.repliedGone', [a0]);

// ---- dms.quoteLabel ----
// da (upstream, compiled): (to, text) => `Svar til ${to}: ${text}`
// en (upstream, compiled): (to, text) => `Reply to ${to}: ${text}`
// kl (upstream, compiled): (to, text) => `Svar til ${to}: ${text}`
String _daQuoteLabel(Object? a0, Object? a1) => todoMessage('dms.quoteLabel', [a0, a1]);
String _enQuoteLabel(Object? a0, Object? a1) => todoMessage('dms.quoteLabel', [a0, a1]);
String _klQuoteLabel(Object? a0, Object? a1) => todoMessage('dms.quoteLabel', [a0, a1]);

// ---- dms.quoteLabelYou ----
// da (upstream, compiled): (text) => `Svar til dig: ${text}`
// en (upstream, compiled): (text) => `Reply to you: ${text}`
// kl (upstream, compiled): (text) => `Svar til dig: ${text}`
String _daQuoteLabelYou(Object? a0) => todoMessage('dms.quoteLabelYou', [a0]);
String _enQuoteLabelYou(Object? a0) => todoMessage('dms.quoteLabelYou', [a0]);
String _klQuoteLabelYou(Object? a0) => todoMessage('dms.quoteLabelYou', [a0]);
