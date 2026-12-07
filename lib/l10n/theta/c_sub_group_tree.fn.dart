// HAND-WRITTEN Dart ports of the function messages in cSubGroupTree.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_sub_group_tree.dart';

typedef CSubGroupTreeWhoMembersFn = String Function(Object? a0);
typedef CSubGroupTreeWhoMembersApprovalFn = String Function(Object? a0);
typedef CSubGroupTreeWhoSavedFn = String Function(Object? a0);
typedef CSubGroupTreePrivacyWarningPublicMembersOnlyFn = String Function(Object? a0);
typedef CSubGroupTreeFlipTitleFn = String Function(Object? a0);
typedef CSubGroupTreeFlipBodyFn = String Function(Object? a0);
typedef CSubGroupTreeFlipMoreFn = String Function(Object? a0);
typedef CSubGroupTreeFlipWithdrawnFn = String Function(Object? a0, Object? a1);
typedef CSubGroupTreeFlipDescendantsFn = String Function(Object? a0);
typedef CSubGroupTreeFlipActorRemovedFn = String Function(Object? a0);
typedef CSubGroupTreeFlipConfirmFn = String Function(Object? a0);
typedef CSubGroupTreeAlsoLeavesFn = String Function(Object? a0);
typedef CSubGroupTreeRemovalAlsoFn = String Function(Object? a0, Object? a1);
typedef CSubGroupTreeRemovalUnknownFn = String Function(Object? a0);
typedef CSubGroupTreeAlsoJoinsFn = String Function(Object? a0);
typedef CSubGroupTreeNowMemberOfAllFn = String Function(Object? a0);
typedef CSubGroupTreeGoToFn = String Function(Object? a0);
typedef CSubGroupTreeInviteeAlsoJoinsFn = String Function(Object? a0, Object? a1);
typedef CSubGroupTreeLinkAlsoJoinsFn = String Function(Object? a0);
typedef CSubGroupTreePlacedUnderFn = String Function(Object? a0);
typedef CSubGroupTreeAttachPickFn = String Function(Object? a0);
typedef CSubGroupTreeAttachTitleFn = String Function(Object? a0);
typedef CSubGroupTreePreviewMembersOnlyFn = String Function(Object? a0);
typedef CSubGroupTreePreviewRemovedFn = String Function(Object? a0);
typedef CSubGroupTreeMembersOnlyMarkerFn = String Function(Object? a0);

// ---- cSubGroupTree.whoMembers ----
// da (upstream, compiled): (parent) => `Medlemmer af ${parent ?? "overgruppen"}`
// en (upstream, compiled): (parent) => `Members of ${parent ?? "the parent group"}`
// kl (upstream, compiled): (parent) => `Medlemmer af ${parent ?? "overgruppen"}`
String _daWhoMembers(Object? a0) => todoMessage('cSubGroupTree.whoMembers', [a0]);
String _enWhoMembers(Object? a0) => todoMessage('cSubGroupTree.whoMembers', [a0]);
String _klWhoMembers(Object? a0) => todoMessage('cSubGroupTree.whoMembers', [a0]);

// ---- cSubGroupTree.whoMembersApproval ----
// da (upstream, compiled): (parent) => `Medlemmer af ${parent ?? "overgruppen"}, efter godkendelse`
// en (upstream, compiled): (parent) => `Members of ${parent ?? "the parent group"}, after approval`
// kl (upstream, compiled): (parent) => `Medlemmer af ${parent ?? "overgruppen"}, efter godkendelse`
String _daWhoMembersApproval(Object? a0) => todoMessage('cSubGroupTree.whoMembersApproval', [a0]);
String _enWhoMembersApproval(Object? a0) => todoMessage('cSubGroupTree.whoMembersApproval', [a0]);
String _klWhoMembersApproval(Object? a0) => todoMessage('cSubGroupTree.whoMembersApproval', [a0]);

// ---- cSubGroupTree.whoSaved ----
// da (upstream, compiled): (answer) => `Gemt: ${answer}.`
// en (upstream, compiled): (answer) => `Saved: ${answer}.`
// kl (upstream, compiled): (answer) => `Gemt: ${answer}.`
String _daWhoSaved(Object? a0) => todoMessage('cSubGroupTree.whoSaved', [a0]);
String _enWhoSaved(Object? a0) => todoMessage('cSubGroupTree.whoSaved', [a0]);
String _klWhoSaved(Object? a0) => todoMessage('cSubGroupTree.whoSaved', [a0]);

// ---- cSubGroupTree.privacyWarningPublicMembersOnly ----
// da (upstream, compiled): (parent) => `Gruppen bliver offentlig for medlemmer af ${parent}. De kan nu se og deltage i gruppen uden godkendelse.`
// en (upstream, compiled): (parent) => `The group will be public to members of ${parent}. They can see it and join without approval.`
// kl (upstream, compiled): (parent) => `Gruppen bliver offentlig for medlemmer af ${parent}. De kan nu se og deltage i gruppen uden godkendelse.`
String _daPrivacyWarningPublicMembersOnly(Object? a0) => todoMessage('cSubGroupTree.privacyWarningPublicMembersOnly', [a0]);
String _enPrivacyWarningPublicMembersOnly(Object? a0) => todoMessage('cSubGroupTree.privacyWarningPublicMembersOnly', [a0]);
String _klPrivacyWarningPublicMembersOnly(Object? a0) => todoMessage('cSubGroupTree.privacyWarningPublicMembersOnly', [a0]);

// ---- cSubGroupTree.flipTitle ----
// da (upstream, compiled): (parent) => `Skift til kun medlemmer af ${parent}?`
// en (upstream, compiled): (parent) => `Switch to only members of ${parent}?`
// kl (upstream, compiled): (parent) => `Skift til kun medlemmer af ${parent}?`
String _daFlipTitle(Object? a0) => todoMessage('cSubGroupTree.flipTitle', [a0]);
String _enFlipTitle(Object? a0) => todoMessage('cSubGroupTree.flipTitle', [a0]);
String _klFlipTitle(Object? a0) => todoMessage('cSubGroupTree.flipTitle', [a0]);

// ---- cSubGroupTree.flipBody ----
// da (upstream, compiled): (parent) => `Disse medlemmer er ikke med i ${parent} og bliver fjernet fra gruppen:`
// en (upstream, compiled): (parent) => `These members are not in ${parent} and will be removed from the group:`
// kl (upstream, compiled): (parent) => `Disse medlemmer er ikke med i ${parent} og bliver fjernet fra gruppen:`
String _daFlipBody(Object? a0) => todoMessage('cSubGroupTree.flipBody', [a0]);
String _enFlipBody(Object? a0) => todoMessage('cSubGroupTree.flipBody', [a0]);
String _klFlipBody(Object? a0) => todoMessage('cSubGroupTree.flipBody', [a0]);

// ---- cSubGroupTree.flipMore ----
// da (upstream, compiled): (n) => n === 1 ? "og 1 mere" : `og ${n} mere`
// en (upstream, compiled): (n) => n === 1 ? "and 1 more" : `and ${n} more`
// kl (upstream, compiled): (n) => n === 1 ? "og 1 mere" : `og ${n} mere`
String _daFlipMore(Object? a0) => todoMessage('cSubGroupTree.flipMore', [a0]);
String _enFlipMore(Object? a0) => todoMessage('cSubGroupTree.flipMore', [a0]);
String _klFlipMore(Object? a0) => todoMessage('cSubGroupTree.flipMore', [a0]);

// ---- cSubGroupTree.flipWithdrawn ----
// da (upstream, compiled): (requests, invitations) => `${list([...requests > 0 ? [n2(requests, "ans\xF8gning", "ans\xF8gninger")] : [], ...invitations > 0 ? [n2(invitations, "invitation", "invitationer")] : []], "og")} tr\xE6kkes ogs\xE5 tilbage.`
// en (upstream, compiled): (requests, invitations) => `${list([...requests > 0 ? [n2(requests, "request", "requests")] : [], ...invitations > 0 ? [n2(invitations, "invitation", "invitations")] : []], "and")} will also be withdrawn.`
// kl (upstream, compiled): (requests, invitations) => `${list([...requests > 0 ? [n2(requests, "ans\xF8gning", "ans\xF8gninger")] : [], ...invitations > 0 ? [n2(invitations, "invitation", "invitationer")] : []], "og")} tr\xE6kkes ogs\xE5 tilbage.`
String _daFlipWithdrawn(Object? a0, Object? a1) => todoMessage('cSubGroupTree.flipWithdrawn', [a0, a1]);
String _enFlipWithdrawn(Object? a0, Object? a1) => todoMessage('cSubGroupTree.flipWithdrawn', [a0, a1]);
String _klFlipWithdrawn(Object? a0, Object? a1) => todoMessage('cSubGroupTree.flipWithdrawn', [a0, a1]);

// ---- cSubGroupTree.flipDescendants ----
// da (upstream, compiled): (n) => n === 1 ? "1 medlemskab i en undergruppe fjernes ogs\xE5." : `${n} medlemskaber i undergrupper fjernes ogs\xE5.`
// en (upstream, compiled): (n) => n === 1 ? "1 membership in a subgroup is also removed." : `${n} memberships in subgroups are also removed.`
// kl (upstream, compiled): (n) => n === 1 ? "1 medlemskab i en undergruppe fjernes ogs\xE5." : `${n} medlemskaber i undergrupper fjernes ogs\xE5.`
String _daFlipDescendants(Object? a0) => todoMessage('cSubGroupTree.flipDescendants', [a0]);
String _enFlipDescendants(Object? a0) => todoMessage('cSubGroupTree.flipDescendants', [a0]);
String _klFlipDescendants(Object? a0) => todoMessage('cSubGroupTree.flipDescendants', [a0]);

// ---- cSubGroupTree.flipActorRemoved ----
// da (upstream, compiled): (parent) => `Du er ikke medlem af ${parent}, s\xE5 du kan ikke g\xF8re gruppen kun for dens medlemmer.`
// en (upstream, compiled): (parent) => `You are not a member of ${parent}, so you cannot make the group members-only.`
// kl (upstream, compiled): (parent) => `Du er ikke medlem af ${parent}, s\xE5 du kan ikke g\xF8re gruppen kun for dens medlemmer.`
String _daFlipActorRemoved(Object? a0) => todoMessage('cSubGroupTree.flipActorRemoved', [a0]);
String _enFlipActorRemoved(Object? a0) => todoMessage('cSubGroupTree.flipActorRemoved', [a0]);
String _klFlipActorRemoved(Object? a0) => todoMessage('cSubGroupTree.flipActorRemoved', [a0]);

// ---- cSubGroupTree.flipConfirm ----
// da (upstream, compiled): (n) => n === 0 ? "Skift" : `Skift og fjern ${n}`
// en (upstream, compiled): (n) => n === 0 ? "Switch" : `Switch and remove ${n}`
// kl (upstream, compiled): (n) => n === 0 ? "Skift" : `Skift og fjern ${n}`
String _daFlipConfirm(Object? a0) => todoMessage('cSubGroupTree.flipConfirm', [a0]);
String _enFlipConfirm(Object? a0) => todoMessage('cSubGroupTree.flipConfirm', [a0]);
String _klFlipConfirm(Object? a0) => todoMessage('cSubGroupTree.flipConfirm', [a0]);

// ---- cSubGroupTree.alsoLeaves ----
// da (upstream, compiled): (names) => `Du forlader ogs\xE5 ${list(names, "og")}.`
// en (upstream, compiled): (names) => `You also leave ${list(names, "and")}.`
// kl (upstream, compiled): (names) => `Du forlader ogs\xE5 ${list(names, "og")}.`
String _daAlsoLeaves(Object? a0) => todoMessage('cSubGroupTree.alsoLeaves', [a0]);
String _enAlsoLeaves(Object? a0) => todoMessage('cSubGroupTree.alsoLeaves', [a0]);
String _klAlsoLeaves(Object? a0) => todoMessage('cSubGroupTree.alsoLeaves', [a0]);

// ---- cSubGroupTree.removalAlso ----
// da (upstream, compiled): (name, groups) => `${name} fjernes ogs\xE5 fra ${list(groups, "og")}.`
// en (upstream, compiled): (name, groups) => `${name} is also removed from ${list(groups, "and")}.`
// kl (upstream, compiled): (name, groups) => `${name} fjernes ogs\xE5 fra ${list(groups, "og")}.`
String _daRemovalAlso(Object? a0, Object? a1) => todoMessage('cSubGroupTree.removalAlso', [a0, a1]);
String _enRemovalAlso(Object? a0, Object? a1) => todoMessage('cSubGroupTree.removalAlso', [a0, a1]);
String _klRemovalAlso(Object? a0, Object? a1) => todoMessage('cSubGroupTree.removalAlso', [a0, a1]);

// ---- cSubGroupTree.removalUnknown ----
// da (upstream, compiled): (name) => `Vi kunne ikke se, om ${name} ogs\xE5 fjernes fra undergrupper.`
// en (upstream, compiled): (name) => `We could not check whether ${name} is also removed from subgroups.`
// kl (upstream, compiled): (name) => `Vi kunne ikke se, om ${name} ogs\xE5 fjernes fra undergrupper.`
String _daRemovalUnknown(Object? a0) => todoMessage('cSubGroupTree.removalUnknown', [a0]);
String _enRemovalUnknown(Object? a0) => todoMessage('cSubGroupTree.removalUnknown', [a0]);
String _klRemovalUnknown(Object? a0) => todoMessage('cSubGroupTree.removalUnknown', [a0]);

// ---- cSubGroupTree.alsoJoins ----
// da (upstream, compiled): (names) => `Du bliver ogs\xE5 medlem af ${list(names, "og")}.`
// en (upstream, compiled): (names) => `You will also become a member of ${list(names, "and")}.`
// kl (upstream, compiled): (names) => `Du bliver ogs\xE5 medlem af ${list(names, "og")}.`
String _daAlsoJoins(Object? a0) => todoMessage('cSubGroupTree.alsoJoins', [a0]);
String _enAlsoJoins(Object? a0) => todoMessage('cSubGroupTree.alsoJoins', [a0]);
String _klAlsoJoins(Object? a0) => todoMessage('cSubGroupTree.alsoJoins', [a0]);

// ---- cSubGroupTree.nowMemberOfAll ----
// da (upstream, compiled): (names) => `Du er nu medlem af ${list(names, "og")}.`
// en (upstream, compiled): (names) => `You are now a member of ${list(names, "and")}.`
// kl (upstream, compiled): (names) => `Du er nu medlem af ${list(names, "og")}.`
String _daNowMemberOfAll(Object? a0) => todoMessage('cSubGroupTree.nowMemberOfAll', [a0]);
String _enNowMemberOfAll(Object? a0) => todoMessage('cSubGroupTree.nowMemberOfAll', [a0]);
String _klNowMemberOfAll(Object? a0) => todoMessage('cSubGroupTree.nowMemberOfAll', [a0]);

// ---- cSubGroupTree.goTo ----
// da (upstream, compiled): (name) => `G\xE5 til ${name}`
// en (upstream, compiled): (name) => `Go to ${name}`
// kl (upstream, compiled): (name) => `G\xE5 til ${name}`
String _daGoTo(Object? a0) => todoMessage('cSubGroupTree.goTo', [a0]);
String _enGoTo(Object? a0) => todoMessage('cSubGroupTree.goTo', [a0]);
String _klGoTo(Object? a0) => todoMessage('cSubGroupTree.goTo', [a0]);

// ---- cSubGroupTree.inviteeAlsoJoins ----
// da (upstream, compiled): (who, names) => `${who} er ikke medlem af ${list(names, "og")} endnu og bliver ogs\xE5 medlem ved at takke ja.`
// en (upstream, compiled): (who, names) => `${who} is not a member of ${list(names, "and")} yet and will also become one by accepting.`
// kl (upstream, compiled): (who, names) => `${who} er ikke medlem af ${list(names, "og")} endnu og bliver ogs\xE5 medlem ved at takke ja.`
String _daInviteeAlsoJoins(Object? a0, Object? a1) => todoMessage('cSubGroupTree.inviteeAlsoJoins', [a0, a1]);
String _enInviteeAlsoJoins(Object? a0, Object? a1) => todoMessage('cSubGroupTree.inviteeAlsoJoins', [a0, a1]);
String _klInviteeAlsoJoins(Object? a0, Object? a1) => todoMessage('cSubGroupTree.inviteeAlsoJoins', [a0, a1]);

// ---- cSubGroupTree.linkAlsoJoins ----
// da (upstream, compiled): (names) => `Linket giver ogs\xE5 adgang til ${list(names, "og")}.`
// en (upstream, compiled): (names) => `The link also gives access to ${list(names, "and")}.`
// kl (upstream, compiled): (names) => `Linket giver ogs\xE5 adgang til ${list(names, "og")}.`
String _daLinkAlsoJoins(Object? a0) => todoMessage('cSubGroupTree.linkAlsoJoins', [a0]);
String _enLinkAlsoJoins(Object? a0) => todoMessage('cSubGroupTree.linkAlsoJoins', [a0]);
String _klLinkAlsoJoins(Object? a0) => todoMessage('cSubGroupTree.linkAlsoJoins', [a0]);

// ---- cSubGroupTree.placedUnder ----
// da (upstream, compiled): (path) => `Gruppen ligger under ${path}.`
// en (upstream, compiled): (path) => `The group sits under ${path}.`
// kl (upstream, compiled): (path) => `Gruppen ligger under ${path}.`
String _daPlacedUnder(Object? a0) => todoMessage('cSubGroupTree.placedUnder', [a0]);
String _enPlacedUnder(Object? a0) => todoMessage('cSubGroupTree.placedUnder', [a0]);
String _klPlacedUnder(Object? a0) => todoMessage('cSubGroupTree.placedUnder', [a0]);

// ---- cSubGroupTree.attachPick ----
// da (upstream, compiled): (name) => `Flyt under ${name}`
// en (upstream, compiled): (name) => `Move under ${name}`
// kl (upstream, compiled): (name) => `Flyt under ${name}`
String _daAttachPick(Object? a0) => todoMessage('cSubGroupTree.attachPick', [a0]);
String _enAttachPick(Object? a0) => todoMessage('cSubGroupTree.attachPick', [a0]);
String _klAttachPick(Object? a0) => todoMessage('cSubGroupTree.attachPick', [a0]);

// ---- cSubGroupTree.attachTitle ----
// da (upstream, compiled): (name) => `Flyt gruppen under ${name}?`
// en (upstream, compiled): (name) => `Move the group under ${name}?`
// kl (upstream, compiled): (name) => `Flyt gruppen under ${name}?`
String _daAttachTitle(Object? a0) => todoMessage('cSubGroupTree.attachTitle', [a0]);
String _enAttachTitle(Object? a0) => todoMessage('cSubGroupTree.attachTitle', [a0]);
String _klAttachTitle(Object? a0) => todoMessage('cSubGroupTree.attachTitle', [a0]);

// ---- cSubGroupTree.previewMembersOnly ----
// da (upstream, compiled): (parent) => `Gruppen bliver kun for medlemmer af ${parent}.`
// en (upstream, compiled): (parent) => `The group becomes only for members of ${parent}.`
// kl (upstream, compiled): (parent) => `Gruppen bliver kun for medlemmer af ${parent}.`
String _daPreviewMembersOnly(Object? a0) => todoMessage('cSubGroupTree.previewMembersOnly', [a0]);
String _enPreviewMembersOnly(Object? a0) => todoMessage('cSubGroupTree.previewMembersOnly', [a0]);
String _klPreviewMembersOnly(Object? a0) => todoMessage('cSubGroupTree.previewMembersOnly', [a0]);

// ---- cSubGroupTree.previewRemoved ----
// da (upstream, compiled): (n) => n === 1 ? "1 medlemskab i en undergruppe fjernes." : `${n} medlemskaber i undergrupper fjernes.`
// en (upstream, compiled): (n) => n === 1 ? "1 membership in a subgroup is removed." : `${n} memberships in subgroups are removed.`
// kl (upstream, compiled): (n) => n === 1 ? "1 medlemskab i en undergruppe fjernes." : `${n} medlemskaber i undergrupper fjernes.`
String _daPreviewRemoved(Object? a0) => todoMessage('cSubGroupTree.previewRemoved', [a0]);
String _enPreviewRemoved(Object? a0) => todoMessage('cSubGroupTree.previewRemoved', [a0]);
String _klPreviewRemoved(Object? a0) => todoMessage('cSubGroupTree.previewRemoved', [a0]);

// ---- cSubGroupTree.membersOnlyMarker ----
// da (upstream, compiled): (parent) => `Kun for medlemmer af ${parent}`
// en (upstream, compiled): (parent) => `Only for members of ${parent}`
// kl (upstream, compiled): (parent) => `Kun for medlemmer af ${parent}`
String _daMembersOnlyMarker(Object? a0) => todoMessage('cSubGroupTree.membersOnlyMarker', [a0]);
String _enMembersOnlyMarker(Object? a0) => todoMessage('cSubGroupTree.membersOnlyMarker', [a0]);
String _klMembersOnlyMarker(Object? a0) => todoMessage('cSubGroupTree.membersOnlyMarker', [a0]);
