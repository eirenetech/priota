// HAND-WRITTEN Dart ports of the function messages in invitations.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'invitations.dart';

typedef InvitationsNowMemberFn = String Function(Object? a0);
typedef InvitationsDeclinedFn = String Function(Object? a0);
typedef InvitationsInvitedToGroupFn = String Function(Object? a0);
typedef InvitationsInvitedToFn = String Function(Object? a0);
typedef InvitationsJoinTitleFn = String Function(Object? a0);
typedef InvitationsInvitingYouFn = String Function(Object? a0);
typedef InvitationsEmailSentFn = String Function(Object? a0, Object? a1);
typedef InvitationsAlreadyMemberFn = String Function(Object? a0);
typedef InvitationsJoinGroupFn = String Function(Object? a0);
typedef InvitationsSignedInAsFn = String Function(Object? a0);
typedef InvitationsInvitedToThetaFn = String Function(Object? a0);
typedef InvitationsRecommendsFn = String Function(Object? a0);
typedef InvitationsEmailSentThetaFn = String Function(Object? a0);
typedef InvitationsApplyToFn = String Function(Object? a0);
typedef InvitationsJoinedGroupFn = String Function(Object? a0);
typedef InvitationsRequestSentToFn = String Function(Object? a0);

// ---- invitations.nowMember ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er nu medlem af ", group, "." ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You're now a member of ", group, "." ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Maanna ilaasortaavutit: ", group, "." ] })
String _daNowMember(Object? a0) => todoMessage('invitations.nowMember', [a0]);
String _enNowMember(Object? a0) => todoMessage('invitations.nowMember', [a0]);
String _klNowMember(Object? a0) => todoMessage('invitations.nowMember', [a0]);

// ---- invitations.declined ----
// da (upstream, compiled): (group) => `Du har afvist invitationen til ${group}.`
// en (upstream, compiled): (group) => `You've declined the invitation to ${group}.`
// kl (upstream, compiled): (group) => `Uunga qaaqqusissut itigartippat: ${group}.`
String _daDeclined(Object? a0) => todoMessage('invitations.declined', [a0]);
String _enDeclined(Object? a0) => todoMessage('invitations.declined', [a0]);
String _klDeclined(Object? a0) => todoMessage('invitations.declined', [a0]);

// ---- invitations.invitedToGroup ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er blevet inviteret til gruppen ", group, ". Vil du acceptere invitationen?" ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You've been invited to the group ", group, ". Would you like to accept the invitation?" ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattanut ukununnga qaaqqusaavutit: ", group, ". Qaaqqusissut akuerissaviuk?" ] })
String _daInvitedToGroup(Object? a0) => todoMessage('invitations.invitedToGroup', [a0]);
String _enInvitedToGroup(Object? a0) => todoMessage('invitations.invitedToGroup', [a0]);
String _klInvitedToGroup(Object? a0) => todoMessage('invitations.invitedToGroup', [a0]);

// ---- invitations.invitedTo ----
// da (upstream, compiled): (group) => `Du er inviteret til ${group}`
// en (upstream, compiled): (group) => `You're invited to ${group}`
// kl (upstream, compiled): (group) => `Uunga qaaqqusaavutit: ${group}`
String _daInvitedTo(Object? a0) => todoMessage('invitations.invitedTo', [a0]);
String _enInvitedTo(Object? a0) => todoMessage('invitations.invitedTo', [a0]);
String _klInvitedTo(Object? a0) => todoMessage('invitations.invitedTo', [a0]);

// ---- invitations.joinTitle ----
// da (upstream, compiled): (group) => `Bliv en del af ${group}`
// en (upstream, compiled): (group) => `Join ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} ilanngugit`
String _daJoinTitle(Object? a0) => todoMessage('invitations.joinTitle', [a0]);
String _enJoinTitle(Object? a0) => todoMessage('invitations.joinTitle', [a0]);
String _klJoinTitle(Object? a0) => todoMessage('invitations.joinTitle', [a0]);

// ---- invitations.invitingYou ----
// da (upstream, compiled): (name) => `${name} inviterer dig`
// en (upstream, compiled): (name) => `${name} is inviting you`
// kl (upstream, compiled): (name) => `${name} inviterer dig`
String _daInvitingYou(Object? a0) => todoMessage('invitations.invitingYou', [a0]);
String _enInvitingYou(Object? a0) => todoMessage('invitations.invitingYou', [a0]);
String _klInvitingYou(Object? a0) => todoMessage('invitations.invitingYou', [a0]);

// ---- invitations.emailSent ----
// da (upstream, compiled): (email, group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en e-mail til ", email, ". F\xF8lg linket i den for at v\xE6lge en adgangskode og komme ind i ", group, "." ] })
// en (upstream, compiled): (email, group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent an email to ", email, ". Follow the link in it to choose a password and get into ", group, "." ] })
// kl (upstream, compiled): (email, group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Uunga e-mail nassiupparput: ", email, ". Linkia toorlugu isissutissamik toqqaagit, taava eqimattanut isissaatit: ", group, "." ] })
String _daEmailSent(Object? a0, Object? a1) => todoMessage('invitations.emailSent', [a0, a1]);
String _enEmailSent(Object? a0, Object? a1) => todoMessage('invitations.emailSent', [a0, a1]);
String _klEmailSent(Object? a0, Object? a1) => todoMessage('invitations.emailSent', [a0, a1]);

// ---- invitations.alreadyMember ----
// da (upstream, compiled): (group) => `Du er allerede medlem af ${group}`
// en (upstream, compiled): (group) => `You're already a member of ${group}`
// kl (upstream, compiled): (group) => `Uani ilaasortaareerputit: ${group}`
String _daAlreadyMember(Object? a0) => todoMessage('invitations.alreadyMember', [a0]);
String _enAlreadyMember(Object? a0) => todoMessage('invitations.alreadyMember', [a0]);
String _klAlreadyMember(Object? a0) => todoMessage('invitations.alreadyMember', [a0]);

// ---- invitations.joinGroup ----
// da (upstream, compiled): (group) => `Bliv medlem af ${group}`
// en (upstream, compiled): (group) => `Join ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} ilaasortanngorit`
String _daJoinGroup(Object? a0) => todoMessage('invitations.joinGroup', [a0]);
String _enJoinGroup(Object? a0) => todoMessage('invitations.joinGroup', [a0]);
String _klJoinGroup(Object? a0) => todoMessage('invitations.joinGroup', [a0]);

// ---- invitations.signedInAs ----
// da (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er logget ind som ", name, "." ] })
// en (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You're signed in as ", name, "." ] })
// kl (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Isersimavutit: ", name, "." ] })
String _daSignedInAs(Object? a0) => todoMessage('invitations.signedInAs', [a0]);
String _enSignedInAs(Object? a0) => todoMessage('invitations.signedInAs', [a0]);
String _klSignedInAs(Object? a0) => todoMessage('invitations.signedInAs', [a0]);

// ---- invitations.invitedToTheta ----
// da (upstream, compiled): (name) => `${name} har inviteret dig til Theta`
// en (upstream, compiled): (name) => `${name} has invited you to Theta`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} Theta-mut qaaqquvaatit`
String _daInvitedToTheta(Object? a0) => todoMessage('invitations.invitedToTheta', [a0]);
String _enInvitedToTheta(Object? a0) => todoMessage('invitations.invitedToTheta', [a0]);
String _klInvitedToTheta(Object? a0) => todoMessage('invitations.invitedToTheta', [a0]);

// ---- invitations.recommends ----
// da (upstream, compiled): (name) => `${name} anbefaler disse grupper`
// en (upstream, compiled): (name) => `${name} recommends these groups`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} eqimattat makku inassutigai`
String _daRecommends(Object? a0) => todoMessage('invitations.recommends', [a0]);
String _enRecommends(Object? a0) => todoMessage('invitations.recommends', [a0]);
String _klRecommends(Object? a0) => todoMessage('invitations.recommends', [a0]);

// ---- invitations.emailSentTheta ----
// da (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en e-mail til ", email, ". F\xF8lg linket i den for at v\xE6lge en adgangskode." ] })
// en (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent an email to ", email, ". Follow the link in it to choose a password." ] })
// kl (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Uunga e-mail nassiupparput: ", email, ". Linkia toorlugu isissutissamik toqqaagit." ] })
String _daEmailSentTheta(Object? a0) => todoMessage('invitations.emailSentTheta', [a0]);
String _enEmailSentTheta(Object? a0) => todoMessage('invitations.emailSentTheta', [a0]);
String _klEmailSentTheta(Object? a0) => todoMessage('invitations.emailSentTheta', [a0]);

// ---- invitations.applyTo ----
// da (upstream, compiled): (group) => `Ans\xF8g om at blive medlem af ${group}`
// en (upstream, compiled): (group) => `Apply to join ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} ilaasortanngornissamut qinnuteqarit`
String _daApplyTo(Object? a0) => todoMessage('invitations.applyTo', [a0]);
String _enApplyTo(Object? a0) => todoMessage('invitations.applyTo', [a0]);
String _klApplyTo(Object? a0) => todoMessage('invitations.applyTo', [a0]);

// ---- invitations.joinedGroup ----
// da (upstream, compiled): (group) => `Du er nu medlem af ${group}`
// en (upstream, compiled): (group) => `You're now a member of ${group}`
// kl (upstream, compiled): (group) => `Maanna ${klCase(group, "-mut", "-imut")} ilaasortanngorputit`
String _daJoinedGroup(Object? a0) => todoMessage('invitations.joinedGroup', [a0]);
String _enJoinedGroup(Object? a0) => todoMessage('invitations.joinedGroup', [a0]);
String _klJoinedGroup(Object? a0) => todoMessage('invitations.joinedGroup', [a0]);

// ---- invitations.requestSentTo ----
// da (upstream, compiled): (group) => `Din anmodning til ${group} er sendt`
// en (upstream, compiled): (group) => `Your request to ${group} has been sent`
// kl (upstream, compiled): (group) => `Qinnuteqaatit ${klCase(group, "-mut", "-imut")} nassiunneqarpoq`
String _daRequestSentTo(Object? a0) => todoMessage('invitations.requestSentTo', [a0]);
String _enRequestSentTo(Object? a0) => todoMessage('invitations.requestSentTo', [a0]);
String _klRequestSentTo(Object? a0) => todoMessage('invitations.requestSentTo', [a0]);
