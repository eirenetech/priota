// HAND-WRITTEN Dart ports of the function messages in cSubGroupTree.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_sub_group_tree.dart';

typedef CSubGroupTreeWhoMembersFn = String Function(String? parent);
typedef CSubGroupTreeWhoMembersApprovalFn = String Function(String? parent);
typedef CSubGroupTreeWhoSavedFn = String Function(String answer);
typedef CSubGroupTreePrivacyWarningPublicMembersOnlyFn = String Function(
  String parent,
);
typedef CSubGroupTreeFlipTitleFn = String Function(String parent);
typedef CSubGroupTreeFlipBodyFn = String Function(String parent);
typedef CSubGroupTreeFlipMoreFn = String Function(num n);
typedef CSubGroupTreeFlipWithdrawnFn = String Function(
  num requests,
  num invitations,
);
typedef CSubGroupTreeFlipDescendantsFn = String Function(num n);
typedef CSubGroupTreeFlipActorRemovedFn = String Function(String parent);
typedef CSubGroupTreeFlipConfirmFn = String Function(num n);
typedef CSubGroupTreeAlsoLeavesFn = String Function(List<String> names);
typedef CSubGroupTreeRemovalAlsoFn = String Function(
  String name,
  List<String> groups,
);
typedef CSubGroupTreeRemovalUnknownFn = String Function(String name);
typedef CSubGroupTreeAlsoJoinsFn = String Function(List<String> names);
typedef CSubGroupTreeNowMemberOfAllFn = String Function(List<String> names);
typedef CSubGroupTreeGoToFn = String Function(String name);
typedef CSubGroupTreeInviteeAlsoJoinsFn = String Function(
  String who,
  List<String> names,
);
typedef CSubGroupTreeLinkAlsoJoinsFn = String Function(List<String> names);
typedef CSubGroupTreePlacedUnderFn = String Function(String path);
typedef CSubGroupTreeAttachPickFn = String Function(String name);
typedef CSubGroupTreeAttachTitleFn = String Function(String name);
typedef CSubGroupTreePreviewMembersOnlyFn = String Function(String parent);
typedef CSubGroupTreePreviewRemovedFn = String Function(num n);
typedef CSubGroupTreeMembersOnlyMarkerFn = String Function(String parent);

/// "A, B og C".
String _list(List<String> items, String and) => items.length < 2
    ? (items.isEmpty ? '' : items[0])
    : '${items.sublist(0, items.length - 1).join(', ')} $and ${items.last}';

/// "1 ansøgning", "2 ansøgninger".
String _n2(num n, String one, String many) => '$n ${n == 1 ? one : many}';

bool _has(String? s) => s != null && s.isNotEmpty;

// ---- cSubGroupTree.whoMembers ----
String _daWhoMembers(String? parent) =>
    'Medlemmer af ${parent ?? 'overgruppen'}';
String _enWhoMembers(String? parent) =>
    'Members of ${parent ?? 'the parent group'}';
String _klWhoMembers(String? parent) =>
    '${_has(parent) ? klCase(parent!, '-mi', '-imi') : 'Eqimattani pingaarnerni'} ilaasortat';

// ---- cSubGroupTree.whoMembersApproval ----
String _daWhoMembersApproval(String? parent) =>
    'Medlemmer af ${parent ?? 'overgruppen'}, efter godkendelse';
String _enWhoMembersApproval(String? parent) =>
    'Members of ${parent ?? 'the parent group'}, after approval';
String _klWhoMembersApproval(String? parent) =>
    '${_has(parent) ? klCase(parent!, '-mi', '-imi') : 'Eqimattani pingaarnerni'} ilaasortat, akuerineqareerunik';

// ---- cSubGroupTree.whoSaved ----
String _daWhoSaved(String answer) => 'Gemt: $answer.';
String _enWhoSaved(String answer) => 'Saved: $answer.';
String _klWhoSaved(String answer) => 'Toqqorneqareerpoq: $answer.';

// ---- cSubGroupTree.privacyWarningPublicMembersOnly ----
String _daPrivacyWarningPublicMembersOnly(String parent) =>
    'Gruppen bliver offentlig for medlemmer af $parent. De kan nu se og deltage i gruppen uden godkendelse.';
String _enPrivacyWarningPublicMembersOnly(String parent) =>
    'The group will be public to members of $parent. They can see it and join without approval.';
String _klPrivacyWarningPublicMembersOnly(String parent) =>
    'Eqimattaq ${klCase(parent, '-mi', '-imi')} ilaasortanut ammasuuvoq. Taakku akuerineqaqqaaratik eqimattaq takusinnaallugulu peqataaffigisinnaavaat.';

// ---- cSubGroupTree.flipTitle ----
String _daFlipTitle(String parent) => 'Skift til kun medlemmer af $parent?';
String _enFlipTitle(String parent) => 'Switch to only members of $parent?';
String _klFlipTitle(String parent) =>
    '$parent: ilaasortanut kisimi atuutilersinniarpiuk?';

// ---- cSubGroupTree.flipBody ----
String _daFlipBody(String parent) =>
    'Disse medlemmer er ikke med i $parent og bliver fjernet fra gruppen:';
String _enFlipBody(String parent) =>
    'These members are not in $parent and will be removed from the group:';
String _klFlipBody(String parent) =>
    'Ilaasortat makku ${klCase(parent, '-mi', '-imi')} ilaasortaanngillat, eqimattamillu piiarneqassapput:';

// ---- cSubGroupTree.flipMore ----
String _daFlipMore(num n) => n == 1 ? 'og 1 mere' : 'og $n mere';
String _enFlipMore(num n) => n == 1 ? 'and 1 more' : 'and $n more';
String _klFlipMore(num n) => 'allat ${klNum(n, '-t', '-it')}';

// ---- cSubGroupTree.flipWithdrawn ----
String _daFlipWithdrawn(num requests, num invitations) =>
    '${_list([if (requests > 0) _n2(requests, 'ansøgning', 'ansøgninger'), if (invitations > 0) _n2(invitations, 'invitation', 'invitationer')], 'og')} trækkes også tilbage.';
String _enFlipWithdrawn(num requests, num invitations) =>
    '${_list([if (requests > 0) _n2(requests, 'request', 'requests'), if (invitations > 0) _n2(invitations, 'invitation', 'invitations')], 'and')} will also be withdrawn.';
String _klFlipWithdrawn(num requests, num invitations) =>
    'Aamma peerneqassapput: ${_list([if (requests > 0) 'qinnuteqaatit ${klNum(requests, '-t', '-it')}', if (invitations > 0) 'qaaqqusissutit ${klNum(invitations, '-t', '-it')}'], 'aamma')}.';

// ---- cSubGroupTree.flipDescendants ----
String _daFlipDescendants(num n) => n == 1
    ? '1 medlemskab i en undergruppe fjernes også.'
    : '$n medlemskaber i undergrupper fjernes også.';
String _enFlipDescendants(num n) => n == 1
    ? '1 membership in a subgroup is also removed.'
    : '$n memberships in subgroups are also removed.';
String _klFlipDescendants(num n) =>
    'Eqimattani ataaniittuni ilaasortaanerit ${klNum(n, '-t', '-it')} aamma peerneqassapput.';

// ---- cSubGroupTree.flipActorRemoved ----
String _daFlipActorRemoved(String parent) =>
    'Du er ikke medlem af $parent, så du kan ikke gøre gruppen kun for dens medlemmer.';
String _enFlipActorRemoved(String parent) =>
    'You are not a member of $parent, so you cannot make the group members-only.';
String _klFlipActorRemoved(String parent) =>
    '${klCase(parent, '-mi', '-imi')} ilaasortaanngilatit, taamaattumik eqimattaq ilaasortanut kisimi atuuttussanngortissinnaanngilat.';

// ---- cSubGroupTree.flipConfirm ----
String _daFlipConfirm(num n) => n == 0 ? 'Skift' : 'Skift og fjern $n';
String _enFlipConfirm(num n) => n == 0 ? 'Switch' : 'Switch and remove $n';
String _klFlipConfirm(num n) => n == 0
    ? 'Allanngortiguk'
    : 'Allanngortiguk ${klNum(n, '-llu', '-illu')} piiarlugit';

// ---- cSubGroupTree.alsoLeaves ----
String _daAlsoLeaves(List<String> names) =>
    'Du forlader også ${_list(names, 'og')}.';
String _enAlsoLeaves(List<String> names) =>
    'You also leave ${_list(names, 'and')}.';
String _klAlsoLeaves(List<String> names) =>
    'Aamma qimassavatit: ${_list(names, 'aamma')}.';

// ---- cSubGroupTree.removalAlso ----
String _daRemovalAlso(String name, List<String> groups) =>
    '$name fjernes også fra ${_list(groups, 'og')}.';
String _enRemovalAlso(String name, List<String> groups) =>
    '$name is also removed from ${_list(groups, 'and')}.';
String _klRemovalAlso(String name, List<String> groups) =>
    '$name aamma peerneqassaaq makkunannga: ${_list(groups, 'aamma')}.';

// ---- cSubGroupTree.removalUnknown ----
String _daRemovalUnknown(String name) =>
    'Vi kunne ikke se, om $name også fjernes fra undergrupper.';
String _enRemovalUnknown(String name) =>
    'We could not check whether $name is also removed from subgroups.';
String _klRemovalUnknown(String name) =>
    'Takusinnaanngilarput $name eqimattanit ataaniittunit aamma peerneqassanersoq.';

// ---- cSubGroupTree.alsoJoins ----
String _daAlsoJoins(List<String> names) =>
    'Du bliver også medlem af ${_list(names, 'og')}.';
String _enAlsoJoins(List<String> names) =>
    'You will also become a member of ${_list(names, 'and')}.';
String _klAlsoJoins(List<String> names) =>
    'Aamma ilaasortanngussaatit: ${_list(names, 'aamma')}.';

// ---- cSubGroupTree.nowMemberOfAll ----
String _daNowMemberOfAll(List<String> names) =>
    'Du er nu medlem af ${_list(names, 'og')}.';
String _enNowMemberOfAll(List<String> names) =>
    'You are now a member of ${_list(names, 'and')}.';
String _klNowMemberOfAll(List<String> names) =>
    'Maanna ilaasortaavutit: ${_list(names, 'aamma')}.';

// ---- cSubGroupTree.goTo ----
String _daGoTo(String name) => 'Gå til $name';
String _enGoTo(String name) => 'Go to $name';
String _klGoTo(String name) => '$name takuuk';

// ---- cSubGroupTree.inviteeAlsoJoins ----
String _daInviteeAlsoJoins(String who, List<String> names) =>
    '$who er ikke medlem af ${_list(names, 'og')} endnu og bliver også medlem ved at takke ja.';
String _enInviteeAlsoJoins(String who, List<String> names) =>
    '$who is not a member of ${_list(names, 'and')} yet and will also become one by accepting.';
String _klInviteeAlsoJoins(String who, List<String> names) =>
    '$who suli ilaasortaanngilaq: ${_list(names, 'aamma')}. Akuerinnikkuni aamma ilaasortanngussaaq.';

// ---- cSubGroupTree.linkAlsoJoins ----
String _daLinkAlsoJoins(List<String> names) =>
    'Linket giver også adgang til ${_list(names, 'og')}.';
String _enLinkAlsoJoins(List<String> names) =>
    'The link also gives access to ${_list(names, 'and')}.';
String _klLinkAlsoJoins(List<String> names) =>
    'Linki aamma iserfiuvoq: ${_list(names, 'aamma')}.';

// ---- cSubGroupTree.placedUnder ----
String _daPlacedUnder(String path) => 'Gruppen ligger under $path.';
String _enPlacedUnder(String path) => 'The group sits under $path.';
String _klPlacedUnder(String path) =>
    'Eqimattaq ${klCase(path, '-p', '-ip')} ataaniippoq.';

// ---- cSubGroupTree.attachPick ----
String _daAttachPick(String name) => 'Flyt under $name';
String _enAttachPick(String name) => 'Move under $name';
String _klAttachPick(String name) =>
    '${klCase(name, '-p', '-ip')} ataanut nuuguk';

// ---- cSubGroupTree.attachTitle ----
String _daAttachTitle(String name) => 'Flyt gruppen under $name?';
String _enAttachTitle(String name) => 'Move the group under $name?';
String _klAttachTitle(String name) =>
    'Eqimattaq ${klCase(name, '-p', '-ip')} ataanut nuunniarpiuk?';

// ---- cSubGroupTree.previewMembersOnly ----
String _daPreviewMembersOnly(String parent) =>
    'Gruppen bliver kun for medlemmer af $parent.';
String _enPreviewMembersOnly(String parent) =>
    'The group becomes only for members of $parent.';
String _klPreviewMembersOnly(String parent) =>
    'Eqimattaq ${klCase(parent, '-mi', '-imi')} ilaasortanut kisimi atuutilissaaq.';

// ---- cSubGroupTree.previewRemoved ----
String _daPreviewRemoved(num n) => n == 1
    ? '1 medlemskab i en undergruppe fjernes.'
    : '$n medlemskaber i undergrupper fjernes.';
String _enPreviewRemoved(num n) => n == 1
    ? '1 membership in a subgroup is removed.'
    : '$n memberships in subgroups are removed.';
String _klPreviewRemoved(num n) =>
    'Eqimattani ataaniittuni ilaasortaanerit ${klNum(n, '-t', '-it')} peerneqassapput.';

// ---- cSubGroupTree.membersOnlyMarker ----
String _daMembersOnlyMarker(String parent) => 'Kun for medlemmer af $parent';
String _enMembersOnlyMarker(String parent) => 'Only for members of $parent';
String _klMembersOnlyMarker(String parent) => '$parent: ilaasortanut kisimi';
