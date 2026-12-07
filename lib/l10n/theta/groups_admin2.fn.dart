// HAND-WRITTEN Dart ports of the function messages in groupsAdmin2.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groups_admin2.dart';

typedef GroupsAdmin2MembersTitleFn = String Function(Object? a0);
typedef GroupsAdmin2RoleForFn = String Function(Object? a0);
typedef GroupsAdmin2ActionsForFn = String Function(Object? a0);
typedef GroupsAdmin2BannedUntilFn = String Function(Object? a0);
typedef GroupsAdmin2JoinedViaFn = String Function(Object? a0, Object? a1);
typedef GroupsAdmin2TempBanDescriptionFn = String Function(Object? a0);
typedef GroupsAdmin2ExpelDescriptionFn = String Function(Object? a0);
typedef GroupsAdmin2BanDescriptionFn = String Function(Object? a0);
typedef GroupsAdmin2LiftSuspensionDescriptionFn = String Function(Object? a0);
typedef GroupsAdmin2InvitationsTitleFn = String Function(Object? a0);
typedef GroupsAdmin2InvitationSentToFn = String Function(Object? a0);
typedef GroupsAdmin2SendInvitationToFn = String Function(Object? a0);
typedef GroupsAdmin2JoinCountFn = String Function(Object? a0);
typedef GroupsAdmin2SentOnFn = String Function(Object? a0);
typedef GroupsAdmin2DeleteInvitationDescriptionFn = String Function(Object? a0);
typedef GroupsAdmin2BroadcastTitleFn = String Function(Object? a0);
typedef GroupsAdmin2BroadcastIntroFn = String Function(Object? a0);
typedef GroupsAdmin2SendingToFn = String Function(Object? a0, Object? a1);
typedef GroupsAdmin2SendToGroupsFn = String Function(Object? a0);
typedef GroupsAdmin2GroupsProgressFn = String Function(Object? a0, Object? a1);
typedef GroupsAdmin2SubGroupsProgressFn = String Function(Object? a0, Object? a1);
typedef GroupsAdmin2BotTitleFn = String Function(Object? a0);

// ---- groupsAdmin2.membersTitle ----
// da (upstream, compiled): (group) => `Medlemmer & roller \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Members & roles \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Medlemmer & roller \xB7 Administration \xB7 ${group}`
String _daMembersTitle(Object? a0) => todoMessage('groupsAdmin2.membersTitle', [a0]);
String _enMembersTitle(Object? a0) => todoMessage('groupsAdmin2.membersTitle', [a0]);
String _klMembersTitle(Object? a0) => todoMessage('groupsAdmin2.membersTitle', [a0]);

// ---- groupsAdmin2.roleFor ----
// da (upstream, compiled): (name) => `Rolle for ${name}`
// en (upstream, compiled): (name) => `Role for ${name}`
// kl (upstream, compiled): (name) => `Rolle for ${name}`
String _daRoleFor(Object? a0) => todoMessage('groupsAdmin2.roleFor', [a0]);
String _enRoleFor(Object? a0) => todoMessage('groupsAdmin2.roleFor', [a0]);
String _klRoleFor(Object? a0) => todoMessage('groupsAdmin2.roleFor', [a0]);

// ---- groupsAdmin2.actionsFor ----
// da (upstream, compiled): (name) => `Handlinger for ${name}`
// en (upstream, compiled): (name) => `Actions for ${name}`
// kl (upstream, compiled): (name) => `Handlinger for ${name}`
String _daActionsFor(Object? a0) => todoMessage('groupsAdmin2.actionsFor', [a0]);
String _enActionsFor(Object? a0) => todoMessage('groupsAdmin2.actionsFor', [a0]);
String _klActionsFor(Object? a0) => todoMessage('groupsAdmin2.actionsFor', [a0]);

// ---- groupsAdmin2.bannedUntil ----
// da (upstream, compiled): (date) => `Til ${date}`
// en (upstream, compiled): (date) => `Until ${date}`
// kl (upstream, compiled): (date) => `${date} tikillugu`
String _daBannedUntil(Object? a0) => todoMessage('groupsAdmin2.bannedUntil', [a0]);
String _enBannedUntil(Object? a0) => todoMessage('groupsAdmin2.bannedUntil', [a0]);
String _klBannedUntil(Object? a0) => todoMessage('groupsAdmin2.bannedUntil', [a0]);

// ---- groupsAdmin2.joinedVia ----
// da (upstream, compiled): (group, by) => by ? `Kom ind via ${group} (inviteret af ${by})` : `Kom ind via ${group}`
// en (upstream, compiled): (group, by) => by ? `Joined through ${group} (invited by ${by})` : `Joined through ${group}`
// kl (upstream, compiled): (group, by) => by ? `Kom ind via ${group} (inviteret af ${by})` : `Kom ind via ${group}`
String _daJoinedVia(Object? a0, Object? a1) => todoMessage('groupsAdmin2.joinedVia', [a0, a1]);
String _enJoinedVia(Object? a0, Object? a1) => todoMessage('groupsAdmin2.joinedVia', [a0, a1]);
String _klJoinedVia(Object? a0, Object? a1) => todoMessage('groupsAdmin2.joinedVia', [a0, a1]);

// ---- groupsAdmin2.tempBanDescription ----
// da (upstream, compiled): (who) => `${who} kan ikke skrive, kommentere eller reagere i gruppen i et antal dage, men er stadig medlem og kan l\xE6se med. Suspensionen oph\xF8rer automatisk.`
// en (upstream, compiled): (who) => `${who} won't be able to post, comment or react in the group for a number of days, but stays a member and can read along. The suspension ends automatically.`
// kl (upstream, compiled): (who) => `${who} kan ikke skrive, kommentere eller reagere i gruppen i et antal dage, men er stadig medlem og kan l\xE6se med. Suspensionen oph\xF8rer automatisk.`
String _daTempBanDescription(Object? a0) => todoMessage('groupsAdmin2.tempBanDescription', [a0]);
String _enTempBanDescription(Object? a0) => todoMessage('groupsAdmin2.tempBanDescription', [a0]);
String _klTempBanDescription(Object? a0) => todoMessage('groupsAdmin2.tempBanDescription', [a0]);

// ---- groupsAdmin2.expelDescription ----
// da (upstream, compiled): (who) => `${who} fjernes fra gruppen, men kan anmode om at blive optaget igen.`
// en (upstream, compiled): (who) => `${who} will be removed from the group, but can ask to join again.`
// kl (upstream, compiled): (who) => `${who} eqimattanit peerneqassaaq, ilanngunneqaqqinnissamulli qinnuteqarsinnaavoq.`
String _daExpelDescription(Object? a0) => todoMessage('groupsAdmin2.expelDescription', [a0]);
String _enExpelDescription(Object? a0) => todoMessage('groupsAdmin2.expelDescription', [a0]);
String _klExpelDescription(Object? a0) => todoMessage('groupsAdmin2.expelDescription', [a0]);

// ---- groupsAdmin2.banDescription ----
// da (upstream, compiled): (who) => `${who} udelukkes permanent fra gruppen og kan ikke genoptages.`
// en (upstream, compiled): (who) => `${who} will be banned from the group permanently and can't rejoin.`
// kl (upstream, compiled): (who) => `${who} eqimattamit peerneqassaaq atuuttuartussamik ilannguteqqissinnaanaviarnanilu.`
String _daBanDescription(Object? a0) => todoMessage('groupsAdmin2.banDescription', [a0]);
String _enBanDescription(Object? a0) => todoMessage('groupsAdmin2.banDescription', [a0]);
String _klBanDescription(Object? a0) => todoMessage('groupsAdmin2.banDescription', [a0]);

// ---- groupsAdmin2.liftSuspensionDescription ----
// da (upstream, compiled): (who) => `${who} kan skrive i gruppen igen med det samme og f\xE5r besked om det.`
// en (upstream, compiled): (who) => `${who} can post in the group again right away, and is told so.`
// kl (upstream, compiled): (who) => `${who} kan skrive i gruppen igen med det samme og f\xE5r besked om det.`
String _daLiftSuspensionDescription(Object? a0) => todoMessage('groupsAdmin2.liftSuspensionDescription', [a0]);
String _enLiftSuspensionDescription(Object? a0) => todoMessage('groupsAdmin2.liftSuspensionDescription', [a0]);
String _klLiftSuspensionDescription(Object? a0) => todoMessage('groupsAdmin2.liftSuspensionDescription', [a0]);

// ---- groupsAdmin2.invitationsTitle ----
// da (upstream, compiled): (group) => `Invitationer \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Invitations \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Invitationer \xB7 Administration \xB7 ${group}`
String _daInvitationsTitle(Object? a0) => todoMessage('groupsAdmin2.invitationsTitle', [a0]);
String _enInvitationsTitle(Object? a0) => todoMessage('groupsAdmin2.invitationsTitle', [a0]);
String _klInvitationsTitle(Object? a0) => todoMessage('groupsAdmin2.invitationsTitle', [a0]);

// ---- groupsAdmin2.invitationSentTo ----
// da (upstream, compiled): (name) => `Invitation sendt til ${name}. Brugeren skal acceptere for at blive medlem.`
// en (upstream, compiled): (name) => `Invitation sent to ${name}. They need to accept it to become a member.`
// kl (upstream, compiled): (name) => `${toName(name)} qaaqqusissut nassiunneqarpoq. Ilaasortanngorniarluni akuersissaaq.`
String _daInvitationSentTo(Object? a0) => todoMessage('groupsAdmin2.invitationSentTo', [a0]);
String _enInvitationSentTo(Object? a0) => todoMessage('groupsAdmin2.invitationSentTo', [a0]);
String _klInvitationSentTo(Object? a0) => todoMessage('groupsAdmin2.invitationSentTo', [a0]);

// ---- groupsAdmin2.sendInvitationTo ----
// da (upstream, compiled): (email) => `Send invitation til ${email}`
// en (upstream, compiled): (email) => `Send an invitation to ${email}`
// kl (upstream, compiled): (email) => `${toName(email)} qaaqqusissut nassiuguk`
String _daSendInvitationTo(Object? a0) => todoMessage('groupsAdmin2.sendInvitationTo', [a0]);
String _enSendInvitationTo(Object? a0) => todoMessage('groupsAdmin2.sendInvitationTo', [a0]);
String _klSendInvitationTo(Object? a0) => todoMessage('groupsAdmin2.sendInvitationTo', [a0]);

// ---- groupsAdmin2.joinCount ----
// da (upstream, compiled): (n) => n === 0 ? "Ingen er kommet ind via linket endnu." : n === 1 ? "1 person er kommet ind via linket." : `${n} personer er kommet ind via linket.`
// en (upstream, compiled): (n) => n === 0 ? "Nobody has joined through the link yet." : n === 1 ? "1 person has joined through the link." : `${n} people have joined through the link.`
// kl (upstream, compiled): (n) => n === 0 ? "Linki atorlugu suli isertoqarsimanngilaq." : n === 1 ? "Linki atorlugu inuk ataaseq isersimavoq." : `${klNum(n, "-t", "-it")} linki atorlugu isersimapput.`
String _daJoinCount(Object? a0) => todoMessage('groupsAdmin2.joinCount', [a0]);
String _enJoinCount(Object? a0) => todoMessage('groupsAdmin2.joinCount', [a0]);
String _klJoinCount(Object? a0) => todoMessage('groupsAdmin2.joinCount', [a0]);

// ---- groupsAdmin2.sentOn ----
// da (upstream, compiled): (date) => `Sendt ${date}`
// en (upstream, compiled): (date) => `Sent ${date}`
// kl (upstream, compiled): (date) => `Nassiunneqarpoq ${date}`
String _daSentOn(Object? a0) => todoMessage('groupsAdmin2.sentOn', [a0]);
String _enSentOn(Object? a0) => todoMessage('groupsAdmin2.sentOn', [a0]);
String _klSentOn(Object? a0) => todoMessage('groupsAdmin2.sentOn', [a0]);

// ---- groupsAdmin2.deleteInvitationDescription ----
// da (upstream, compiled): (label) => `${label} kan ikke l\xE6ngere bruge invitationen. Du kan sende en ny bagefter.`
// en (upstream, compiled): (label) => `${label} will no longer be able to use the invitation. You can send a new one afterwards.`
// kl (upstream, compiled): (label) => `${label} qaaqqusissut atorsinnaajunnaassaaq. Kingorna nutaamik nassiussisinnaavutit.`
String _daDeleteInvitationDescription(Object? a0) => todoMessage('groupsAdmin2.deleteInvitationDescription', [a0]);
String _enDeleteInvitationDescription(Object? a0) => todoMessage('groupsAdmin2.deleteInvitationDescription', [a0]);
String _klDeleteInvitationDescription(Object? a0) => todoMessage('groupsAdmin2.deleteInvitationDescription', [a0]);

// ---- groupsAdmin2.broadcastTitle ----
// da (upstream, compiled): (group) => `Massepost \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Broadcast \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Massepost \xB7 Administration \xB7 ${group}`
String _daBroadcastTitle(Object? a0) => todoMessage('groupsAdmin2.broadcastTitle', [a0]);
String _enBroadcastTitle(Object? a0) => todoMessage('groupsAdmin2.broadcastTitle', [a0]);
String _klBroadcastTitle(Object? a0) => todoMessage('groupsAdmin2.broadcastTitle', [a0]);

// ---- groupsAdmin2.broadcastIntro ----
// da (upstream, compiled): (group) => `Sl\xE5 \xE9t opslag op i alle undergrupper p\xE5 \xE9n gang. Hvert opslag f\xE5r sin egen kommentartr\xE5d i hver gruppe og markeres som sendt fra ${group}.`
// en (upstream, compiled): (group) => `Publish one post in every subgroup at once. Each post gets its own comment thread in each group and is marked as sent from ${group}.`
// kl (upstream, compiled): (group) => `Allagarsiussaq ataaseq eqimattanut ataaniittunut tamanut ataatsikkut allagarsiuguk. Allagarsiussaq eqimattani tamani immikkut oqaaseqarfeqassaaq, ${fromName(group)} nassiunneqartutullu nalunaaqutserneqassaaq.`
String _daBroadcastIntro(Object? a0) => todoMessage('groupsAdmin2.broadcastIntro', [a0]);
String _enBroadcastIntro(Object? a0) => todoMessage('groupsAdmin2.broadcastIntro', [a0]);
String _klBroadcastIntro(Object? a0) => todoMessage('groupsAdmin2.broadcastIntro', [a0]);

// ---- groupsAdmin2.sendingTo ----
// da (upstream, compiled): (count, total) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Sendes til ", count, " af", " ", total, " undergrupper" ] })
// en (upstream, compiled): (count, total) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Sending to ", count, " of", " ", total, " ", total === 1 ? "subgroup" : "subgroups" ] })
// kl (upstream, compiled): (count, total) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattat ataaniittut ", total, "-t ilaannut", " ", count, "-nut nassiunneqassaaq" ] })
String _daSendingTo(Object? a0, Object? a1) => todoMessage('groupsAdmin2.sendingTo', [a0, a1]);
String _enSendingTo(Object? a0, Object? a1) => todoMessage('groupsAdmin2.sendingTo', [a0, a1]);
String _klSendingTo(Object? a0, Object? a1) => todoMessage('groupsAdmin2.sendingTo', [a0, a1]);

// ---- groupsAdmin2.sendToGroups ----
// da (upstream, compiled): (n) => `Send til ${n} grupper`
// en (upstream, compiled): (n) => n === 1 ? "Send to 1 group" : `Send to ${n} groups`
// kl (upstream, compiled): (n) => `Eqimattanut ${n}-nut nassiuguk`
String _daSendToGroups(Object? a0) => todoMessage('groupsAdmin2.sendToGroups', [a0]);
String _enSendToGroups(Object? a0) => todoMessage('groupsAdmin2.sendToGroups', [a0]);
String _klSendToGroups(Object? a0) => todoMessage('groupsAdmin2.sendToGroups', [a0]);

// ---- groupsAdmin2.groupsProgress ----
// da (upstream, compiled): (done, total) => `${done} af ${total} grupper`
// en (upstream, compiled): (done, total) => `${done} of ${total} ${total === 1 ? "group" : "groups"}`
// kl (upstream, compiled): (done, total) => `eqimattat ${total}-t ilaat ${done}`
String _daGroupsProgress(Object? a0, Object? a1) => todoMessage('groupsAdmin2.groupsProgress', [a0, a1]);
String _enGroupsProgress(Object? a0, Object? a1) => todoMessage('groupsAdmin2.groupsProgress', [a0, a1]);
String _klGroupsProgress(Object? a0, Object? a1) => todoMessage('groupsAdmin2.groupsProgress', [a0, a1]);

// ---- groupsAdmin2.subGroupsProgress ----
// da (upstream, compiled): (done, total) => `${done} af ${total} undergrupper`
// en (upstream, compiled): (done, total) => `${done} of ${total} ${total === 1 ? "subgroup" : "subgroups"}`
// kl (upstream, compiled): (done, total) => `eqimattat ataaniittut ${total}-t ilaat ${done}`
String _daSubGroupsProgress(Object? a0, Object? a1) => todoMessage('groupsAdmin2.subGroupsProgress', [a0, a1]);
String _enSubGroupsProgress(Object? a0, Object? a1) => todoMessage('groupsAdmin2.subGroupsProgress', [a0, a1]);
String _klSubGroupsProgress(Object? a0, Object? a1) => todoMessage('groupsAdmin2.subGroupsProgress', [a0, a1]);

// ---- groupsAdmin2.botTitle ----
// da (upstream, compiled): (group) => `Bot \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Bot \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Bot \xB7 Administration \xB7 ${group}`
String _daBotTitle(Object? a0) => todoMessage('groupsAdmin2.botTitle', [a0]);
String _enBotTitle(Object? a0) => todoMessage('groupsAdmin2.botTitle', [a0]);
String _klBotTitle(Object? a0) => todoMessage('groupsAdmin2.botTitle', [a0]);
