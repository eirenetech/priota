// HAND-WRITTEN Dart ports of the function messages in groupsAdmin2.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'groups_admin2.dart';

typedef GroupsAdmin2MembersTitleFn = String Function(String group);
typedef GroupsAdmin2RoleForFn = String Function(String name);
typedef GroupsAdmin2ActionsForFn = String Function(String name);
typedef GroupsAdmin2BannedUntilFn = String Function(String date);
typedef GroupsAdmin2JoinedViaFn = String Function(String group, String? by);
typedef GroupsAdmin2TempBanDescriptionFn = String Function(String who);
typedef GroupsAdmin2ExpelDescriptionFn = String Function(String who);
typedef GroupsAdmin2BanDescriptionFn = String Function(String who);
typedef GroupsAdmin2LiftSuspensionDescriptionFn = String Function(String who);
typedef GroupsAdmin2InvitationsTitleFn = String Function(String group);
typedef GroupsAdmin2InvitationSentToFn = String Function(String name);
typedef GroupsAdmin2SendInvitationToFn = String Function(String email);
typedef GroupsAdmin2JoinCountFn = String Function(num n);
typedef GroupsAdmin2SentOnFn = String Function(String date);
typedef GroupsAdmin2DeleteInvitationDescriptionFn = String Function(
  String label,
);
typedef GroupsAdmin2BroadcastTitleFn = String Function(String group);
typedef GroupsAdmin2BroadcastIntroFn = String Function(String group);
typedef GroupsAdmin2SendingToFn = RichMsg Function(RichSpan count, num total);
typedef GroupsAdmin2SendToGroupsFn = String Function(num n);
typedef GroupsAdmin2GroupsProgressFn = String Function(num done, num total);
typedef GroupsAdmin2SubGroupsProgressFn = String Function(num done, num total);
typedef GroupsAdmin2BotTitleFn = String Function(String group);

// ---- groupsAdmin2.membersTitle ----
// da (upstream, compiled): (group) => `Medlemmer & roller \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Members & roles \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Medlemmer & roller \xB7 Administration \xB7 ${group}`
String _daMembersTitle(String group) =>
    'Medlemmer & roller · Administration · $group';
String _enMembersTitle(String group) =>
    'Members & roles · Administration · $group';
String _klMembersTitle(String group) =>
    'Ilaasortat & atuuffiit · Aqutsineq · $group';

// ---- groupsAdmin2.roleFor ----
// da (upstream, compiled): (name) => `Rolle for ${name}`
// en (upstream, compiled): (name) => `Role for ${name}`
// kl (upstream, compiled): (name) => `Rolle for ${name}`
String _daRoleFor(String name) => 'Rolle for $name';
String _enRoleFor(String name) => 'Role for $name';
String _klRoleFor(String name) => 'Inissisimaffik: $name';

// ---- groupsAdmin2.actionsFor ----
// da (upstream, compiled): (name) => `Handlinger for ${name}`
// en (upstream, compiled): (name) => `Actions for ${name}`
// kl (upstream, compiled): (name) => `Handlinger for ${name}`
String _daActionsFor(String name) => 'Handlinger for $name';
String _enActionsFor(String name) => 'Actions for $name';
String _klActionsFor(String name) => 'Iliuutsit: $name';

// ---- groupsAdmin2.bannedUntil ----
// da (upstream, compiled): (date) => `Til ${date}`
// en (upstream, compiled): (date) => `Until ${date}`
// kl (upstream, compiled): (date) => `${date} tikillugu`
String _daBannedUntil(String date) => 'Til $date';
String _enBannedUntil(String date) => 'Until $date';
String _klBannedUntil(String date) => '$date tikillugu';

// ---- groupsAdmin2.joinedVia ----
// da (upstream, compiled): (group, by) => by ? `Kom ind via ${group} (inviteret af ${by})` : `Kom ind via ${group}`
// en (upstream, compiled): (group, by) => by ? `Joined through ${group} (invited by ${by})` : `Joined through ${group}`
// kl (upstream, compiled): (group, by) => by ? `Kom ind via ${group} (inviteret af ${by})` : `Kom ind via ${group}`
String _daJoinedVia(String group, String? by) => by != null && by.isNotEmpty
    ? 'Kom ind via $group (inviteret af $by)'
    : 'Kom ind via $group';
String _enJoinedVia(String group, String? by) => by != null && by.isNotEmpty
    ? 'Joined through $group (invited by $by)'
    : 'Joined through $group';
String _klJoinedVia(String group, String? by) => by != null && by.isNotEmpty
    ? '$group aqqutigalugu iserpoq (qaaqqusisoq: $by)'
    : '$group aqqutigalugu iserpoq';

// ---- groupsAdmin2.tempBanDescription ----
// da (upstream, compiled): (who) => `${who} kan ikke skrive, kommentere eller reagere i gruppen i et antal dage, men er stadig medlem og kan l\xE6se med. Suspensionen oph\xF8rer automatisk.`
// en (upstream, compiled): (who) => `${who} won't be able to post, comment or react in the group for a number of days, but stays a member and can read along. The suspension ends automatically.`
// kl (upstream, compiled): (who) => `${who} kan ikke skrive, kommentere eller reagere i gruppen i et antal dage, men er stadig medlem og kan l\xE6se med. Suspensionen oph\xF8rer automatisk.`
String _daTempBanDescription(String who) =>
    '$who kan ikke skrive, kommentere eller reagere i gruppen i et antal dage, men er stadig medlem og kan læse med. '
    'Suspensionen ophører automatisk.';
String _enTempBanDescription(String who) =>
    "$who won't be able to post, comment or react in the group for a number of days, but stays a member and can "
    'read along. The suspension ends automatically.';
String _klTempBanDescription(String who) =>
    '$who ulluni aalajangersimasuni eqimattami allasinnaanngilaq, oqaaseqarsinnaanngilaq qisuariarsinnaanngilarlu, '
    'ilaasortaagaluarpoq atuarsinnaallunilu. Tunuartitaanera nammineq atorunnaassaaq.';

// ---- groupsAdmin2.expelDescription ----
// da (upstream, compiled): (who) => `${who} fjernes fra gruppen, men kan anmode om at blive optaget igen.`
// en (upstream, compiled): (who) => `${who} will be removed from the group, but can ask to join again.`
// kl (upstream, compiled): (who) => `${who} eqimattanit peerneqassaaq, ilanngunneqaqqinnissamulli qinnuteqarsinnaavoq.`
String _daExpelDescription(String who) =>
    '$who fjernes fra gruppen, men kan anmode om at blive optaget igen.';
String _enExpelDescription(String who) =>
    '$who will be removed from the group, but can ask to join again.';
String _klExpelDescription(String who) =>
    '$who eqimattanit peerneqassaaq, ilanngunneqaqqinnissamulli qinnuteqarsinnaavoq.';

// ---- groupsAdmin2.banDescription ----
// da (upstream, compiled): (who) => `${who} udelukkes permanent fra gruppen og kan ikke genoptages.`
// en (upstream, compiled): (who) => `${who} will be banned from the group permanently and can't rejoin.`
// kl (upstream, compiled): (who) => `${who} eqimattamit peerneqassaaq atuuttuartussamik ilannguteqqissinnaanaviarnanilu.`
String _daBanDescription(String who) =>
    '$who udelukkes permanent fra gruppen og kan ikke genoptages.';
String _enBanDescription(String who) =>
    "$who will be banned from the group permanently and can't rejoin.";
String _klBanDescription(String who) =>
    '$who eqimattamit peerneqassaaq atuuttuartussamik ilannguteqqissinnaanaviarnanilu.';

// ---- groupsAdmin2.liftSuspensionDescription ----
// da (upstream, compiled): (who) => `${who} kan skrive i gruppen igen med det samme og f\xE5r besked om det.`
// en (upstream, compiled): (who) => `${who} can post in the group again right away, and is told so.`
// kl (upstream, compiled): (who) => `${who} kan skrive i gruppen igen med det samme og f\xE5r besked om det.`
String _daLiftSuspensionDescription(String who) =>
    '$who kan skrive i gruppen igen med det samme og får besked om det.';
String _enLiftSuspensionDescription(String who) =>
    '$who can post in the group again right away, and is told so.';
String _klLiftSuspensionDescription(String who) =>
    '$who eqimattami erniinnaq allaqqissinnaalissaaq, tamannalu ilisimatitsissutigineqassaaq.';

// ---- groupsAdmin2.invitationsTitle ----
// da (upstream, compiled): (group) => `Invitationer \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Invitations \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Invitationer \xB7 Administration \xB7 ${group}`
String _daInvitationsTitle(String group) =>
    'Invitationer · Administration · $group';
String _enInvitationsTitle(String group) =>
    'Invitations · Administration · $group';
String _klInvitationsTitle(String group) =>
    'Qaaqqusissutit · Aqutsineq · $group';

// ---- groupsAdmin2.invitationSentTo ----
// da (upstream, compiled): (name) => `Invitation sendt til ${name}. Brugeren skal acceptere for at blive medlem.`
// en (upstream, compiled): (name) => `Invitation sent to ${name}. They need to accept it to become a member.`
// kl (upstream, compiled): (name) => `${toName(name)} qaaqqusissut nassiunneqarpoq. Ilaasortanngorniarluni akuersissaaq.`
String _daInvitationSentTo(String name) =>
    'Invitation sendt til $name. Brugeren skal acceptere for at blive medlem.';
String _enInvitationSentTo(String name) =>
    'Invitation sent to $name. They need to accept it to become a member.';
String _klInvitationSentTo(String name) =>
    '${_toName(name)} qaaqqusissut nassiunneqarpoq. Ilaasortanngorniarluni akuersissaaq.';

// ---- groupsAdmin2.sendInvitationTo ----
// da (upstream, compiled): (email) => `Send invitation til ${email}`
// en (upstream, compiled): (email) => `Send an invitation to ${email}`
// kl (upstream, compiled): (email) => `${toName(email)} qaaqqusissut nassiuguk`
String _daSendInvitationTo(String email) => 'Send invitation til $email';
String _enSendInvitationTo(String email) => 'Send an invitation to $email';
String _klSendInvitationTo(String email) =>
    '${_toName(email)} qaaqqusissut nassiuguk';

// ---- groupsAdmin2.joinCount ----
// da (upstream, compiled): (n) => n === 0 ? "Ingen er kommet ind via linket endnu." : n === 1 ? "1 person er kommet ind via linket." : `${n} personer er kommet ind via linket.`
// en (upstream, compiled): (n) => n === 0 ? "Nobody has joined through the link yet." : n === 1 ? "1 person has joined through the link." : `${n} people have joined through the link.`
// kl (upstream, compiled): (n) => n === 0 ? "Linki atorlugu suli isertoqarsimanngilaq." : n === 1 ? "Linki atorlugu inuk ataaseq isersimavoq." : `${klNum(n, "-t", "-it")} linki atorlugu isersimapput.`
String _daJoinCount(num n) => n == 0
    ? 'Ingen er kommet ind via linket endnu.'
    : n == 1
    ? '1 person er kommet ind via linket.'
    : '$n personer er kommet ind via linket.';
String _enJoinCount(num n) => n == 0
    ? 'Nobody has joined through the link yet.'
    : n == 1
    ? '1 person has joined through the link.'
    : '$n people have joined through the link.';
String _klJoinCount(num n) => n == 0
    ? 'Linki atorlugu suli isertoqarsimanngilaq.'
    : n == 1
    ? 'Linki atorlugu inuk ataaseq isersimavoq.'
    : '${klNum(n, '-t', '-it')} linki atorlugu isersimapput.';

// ---- groupsAdmin2.sentOn ----
// da (upstream, compiled): (date) => `Sendt ${date}`
// en (upstream, compiled): (date) => `Sent ${date}`
// kl (upstream, compiled): (date) => `Nassiunneqarpoq ${date}`
String _daSentOn(String date) => 'Sendt $date';
String _enSentOn(String date) => 'Sent $date';
String _klSentOn(String date) => 'Nassiunneqarpoq $date';

// ---- groupsAdmin2.deleteInvitationDescription ----
// da (upstream, compiled): (label) => `${label} kan ikke l\xE6ngere bruge invitationen. Du kan sende en ny bagefter.`
// en (upstream, compiled): (label) => `${label} will no longer be able to use the invitation. You can send a new one afterwards.`
// kl (upstream, compiled): (label) => `${label} qaaqqusissut atorsinnaajunnaassaaq. Kingorna nutaamik nassiussisinnaavutit.`
String _daDeleteInvitationDescription(String label) =>
    '$label kan ikke længere bruge invitationen. Du kan sende en ny bagefter.';
String _enDeleteInvitationDescription(String label) =>
    '$label will no longer be able to use the invitation. You can send a new one afterwards.';
String _klDeleteInvitationDescription(String label) =>
    '$label qaaqqusissut atorsinnaajunnaassaaq. Kingorna nutaamik nassiussisinnaavutit.';

// ---- groupsAdmin2.broadcastTitle ----
// da (upstream, compiled): (group) => `Massepost \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Broadcast \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Massepost \xB7 Administration \xB7 ${group}`
String _daBroadcastTitle(String group) => 'Massepost · Administration · $group';
String _enBroadcastTitle(String group) => 'Broadcast · Administration · $group';
String _klBroadcastTitle(String group) =>
    'Ataatsikkut nassiussaq · Aqutsineq · $group';

// ---- groupsAdmin2.broadcastIntro ----
// da (upstream, compiled): (group) => `Sl\xE5 \xE9t opslag op i alle undergrupper p\xE5 \xE9n gang. Hvert opslag f\xE5r sin egen kommentartr\xE5d i hver gruppe og markeres som sendt fra ${group}.`
// en (upstream, compiled): (group) => `Publish one post in every subgroup at once. Each post gets its own comment thread in each group and is marked as sent from ${group}.`
// kl (upstream, compiled): (group) => `Allagarsiussaq ataaseq eqimattanut ataaniittunut tamanut ataatsikkut allagarsiuguk. Allagarsiussaq eqimattani tamani immikkut oqaaseqarfeqassaaq, ${fromName(group)} nassiunneqartutullu nalunaaqutserneqassaaq.`
String _daBroadcastIntro(String group) =>
    'Slå ét opslag op i alle undergrupper på én gang. Hvert opslag får sin egen kommentartråd i hver gruppe og '
    'markeres som sendt fra $group.';
String _enBroadcastIntro(String group) =>
    'Publish one post in every subgroup at once. Each post gets its own comment thread in each group and is marked '
    'as sent from $group.';
String _klBroadcastIntro(String group) =>
    'Allagarsiussaq ataaseq eqimattanut ataaniittunut tamanut ataatsikkut allagarsiuguk. Allagarsiussaq eqimattani '
    'tamani immikkut oqaaseqarfeqassaaq, ${_fromName(group)} nassiunneqartutullu nalunaaqutserneqassaaq.';

// ---- groupsAdmin2.sendingTo ----
// da (upstream, compiled): (count, total) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Sendes til ", count, " af", " ", total, " undergrupper" ] })
// en (upstream, compiled): (count, total) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Sending to ", count, " of", " ", total, " ", total === 1 ? "subgroup" : "subgroups" ] })
// kl (upstream, compiled): (count, total) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattat ataaniittut ", total, "-t ilaannut", " ", count, "-nut nassiunneqassaaq" ] })
RichMsg _daSendingTo(RichSpan count, num total) => RichMsg([
  const RichSpan.text('Sendes til '),
  count,
  RichSpan.text(' af $total undergrupper'),
]);
RichMsg _enSendingTo(RichSpan count, num total) => RichMsg([
  const RichSpan.text('Sending to '),
  count,
  RichSpan.text(' of $total ${total == 1 ? 'subgroup' : 'subgroups'}'),
]);
RichMsg _klSendingTo(RichSpan count, num total) => RichMsg([
  RichSpan.text('Eqimattat ataaniittut $total-t ilaannut '),
  count,
  const RichSpan.text('-nut nassiunneqassaaq'),
]);

// ---- groupsAdmin2.sendToGroups ----
// da (upstream, compiled): (n) => `Send til ${n} grupper`
// en (upstream, compiled): (n) => n === 1 ? "Send to 1 group" : `Send to ${n} groups`
// kl (upstream, compiled): (n) => `Eqimattanut ${n}-nut nassiuguk`
String _daSendToGroups(num n) => 'Send til $n grupper';
String _enSendToGroups(num n) =>
    n == 1 ? 'Send to 1 group' : 'Send to $n groups';
String _klSendToGroups(num n) => 'Eqimattanut $n-nut nassiuguk';

// ---- groupsAdmin2.groupsProgress ----
// da (upstream, compiled): (done, total) => `${done} af ${total} grupper`
// en (upstream, compiled): (done, total) => `${done} of ${total} ${total === 1 ? "group" : "groups"}`
// kl (upstream, compiled): (done, total) => `eqimattat ${total}-t ilaat ${done}`
String _daGroupsProgress(num done, num total) => '$done af $total grupper';
String _enGroupsProgress(num done, num total) =>
    '$done of $total ${total == 1 ? 'group' : 'groups'}';
String _klGroupsProgress(num done, num total) =>
    'eqimattat $total-t ilaat $done';

// ---- groupsAdmin2.subGroupsProgress ----
// da (upstream, compiled): (done, total) => `${done} af ${total} undergrupper`
// en (upstream, compiled): (done, total) => `${done} of ${total} ${total === 1 ? "subgroup" : "subgroups"}`
// kl (upstream, compiled): (done, total) => `eqimattat ataaniittut ${total}-t ilaat ${done}`
String _daSubGroupsProgress(num done, num total) =>
    '$done af $total undergrupper';
String _enSubGroupsProgress(num done, num total) =>
    '$done of $total ${total == 1 ? 'subgroup' : 'subgroups'}';
String _klSubGroupsProgress(num done, num total) =>
    'eqimattat ataaniittut $total-t ilaat $done';

// ---- groupsAdmin2.botTitle ----
// da (upstream, compiled): (group) => `Bot \xB7 Administration \xB7 ${group}`
// en (upstream, compiled): (group) => `Bot \xB7 Administration \xB7 ${group}`
// kl (upstream, compiled): (group) => `Bot \xB7 Administration \xB7 ${group}`
String _daBotTitle(String group) => 'Bot · Administration · $group';
String _enBotTitle(String group) => 'Bot · Administration · $group';
String _klBotTitle(String group) => 'Botti · Aqutsineq · $group';

/// Ablative ("from X") on a name: `-mit` after a vowel, `-imit` after a consonant.
String _fromName(String name) => klCase(name, '-mit', '-imit');

/// Allative ("to X") on a name or an address.
String _toName(String name) => klCase(name, '-mut', '-imut');
