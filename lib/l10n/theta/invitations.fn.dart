// HAND-WRITTEN Dart ports of the function messages in invitations.tsx
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'invitations.dart';

typedef InvitationsNowMemberFn = RichMsg Function(RichSpan group);
typedef InvitationsDeclinedFn = String Function(String group);
typedef InvitationsInvitedToGroupFn = RichMsg Function(RichSpan group);
typedef InvitationsInvitedToFn = String Function(String group);
typedef InvitationsJoinTitleFn = String Function(String group);
typedef InvitationsInvitingYouFn = String Function(String name);
typedef InvitationsEmailSentFn = RichMsg Function(RichSpan email, String group);
typedef InvitationsAlreadyMemberFn = String Function(String group);
typedef InvitationsJoinGroupFn = String Function(String group);
typedef InvitationsSignedInAsFn = RichMsg Function(RichSpan name);
typedef InvitationsInvitedToThetaFn = String Function(String name);
typedef InvitationsRecommendsFn = String Function(String name);
typedef InvitationsEmailSentThetaFn = RichMsg Function(RichSpan email);
typedef InvitationsApplyToFn = String Function(String group);
typedef InvitationsJoinedGroupFn = String Function(String group);
typedef InvitationsRequestSentToFn = String Function(String group);

// ---- invitations.nowMember ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er nu medlem af ", group, "." ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You're now a member of ", group, "." ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Maanna ilaasortaavutit: ", group, "." ] })
RichMsg _daNowMember(RichSpan group) =>
    _rich(['Du er nu medlem af ', group, '.']);
RichMsg _enNowMember(RichSpan group) =>
    _rich(["You're now a member of ", group, '.']);
RichMsg _klNowMember(RichSpan group) =>
    _rich(['Maanna ilaasortaavutit: ', group, '.']);

// ---- invitations.declined ----
// da (upstream, compiled): (group) => `Du har afvist invitationen til ${group}.`
// en (upstream, compiled): (group) => `You've declined the invitation to ${group}.`
// kl (upstream, compiled): (group) => `Uunga qaaqqusissut itigartippat: ${group}.`
String _daDeclined(String group) => 'Du har afvist invitationen til $group.';
String _enDeclined(String group) => "You've declined the invitation to $group.";
String _klDeclined(String group) => 'Uunga qaaqqusissut itigartippat: $group.';

// ---- invitations.invitedToGroup ----
// da (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er blevet inviteret til gruppen ", group, ". Vil du acceptere invitationen?" ] })
// en (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You've been invited to the group ", group, ". Would you like to accept the invitation?" ] })
// kl (upstream, compiled): (group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Eqimattanut ukununnga qaaqqusaavutit: ", group, ". Qaaqqusissut akuerissaviuk?" ] })
RichMsg _daInvitedToGroup(RichSpan group) => _rich([
  'Du er blevet inviteret til gruppen ',
  group,
  '. Vil du acceptere invitationen?',
]);
RichMsg _enInvitedToGroup(RichSpan group) => _rich([
  "You've been invited to the group ",
  group,
  '. Would you like to accept the invitation?',
]);
RichMsg _klInvitedToGroup(RichSpan group) => _rich([
  'Eqimattanut ukununnga qaaqqusaavutit: ',
  group,
  '. Qaaqqusissut akuerissaviuk?',
]);

// ---- invitations.invitedTo ----
// da (upstream, compiled): (group) => `Du er inviteret til ${group}`
// en (upstream, compiled): (group) => `You're invited to ${group}`
// kl (upstream, compiled): (group) => `Uunga qaaqqusaavutit: ${group}`
String _daInvitedTo(String group) => 'Du er inviteret til $group';
String _enInvitedTo(String group) => "You're invited to $group";
String _klInvitedTo(String group) => 'Uunga qaaqqusaavutit: $group';

// ---- invitations.joinTitle ----
// da (upstream, compiled): (group) => `Bliv en del af ${group}`
// en (upstream, compiled): (group) => `Join ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} ilanngugit`
String _daJoinTitle(String group) => 'Bliv en del af $group';
String _enJoinTitle(String group) => 'Join $group';
String _klJoinTitle(String group) =>
    '${klCase(group, '-mut', '-imut')} ilanngugit';

// ---- invitations.invitingYou ----
// da (upstream, compiled): (name) => `${name} inviterer dig`
// en (upstream, compiled): (name) => `${name} is inviting you`
// kl (upstream, compiled): (name) => `${name} inviterer dig`
String _daInvitingYou(String name) => '$name inviterer dig';
String _enInvitingYou(String name) => '$name is inviting you';
String _klInvitingYou(String name) =>
    '${klCase(name, '-p', '-ip')} qaaqquvaatit';

// ---- invitations.emailSent ----
// da (upstream, compiled): (email, group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en e-mail til ", email, ". F\xF8lg linket i den for at v\xE6lge en adgangskode og komme ind i ", group, "." ] })
// en (upstream, compiled): (email, group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent an email to ", email, ". Follow the link in it to choose a password and get into ", group, "." ] })
// kl (upstream, compiled): (email, group) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Uunga e-mail nassiupparput: ", email, ". Linkia toorlugu isissutissamik toqqaagit, taava eqimattanut isissaatit: ", group, "." ] })
RichMsg _daEmailSent(RichSpan email, String group) => _rich([
  'Vi har sendt en e-mail til ',
  email,
  '. Følg linket i den for at vælge en adgangskode og komme ind i ',
  group,
  '.',
]);
RichMsg _enEmailSent(RichSpan email, String group) => _rich([
  "We've sent an email to ",
  email,
  '. Follow the link in it to choose a password and get into ',
  group,
  '.',
]);
RichMsg _klEmailSent(RichSpan email, String group) => _rich([
  'Uunga e-mail nassiupparput: ',
  email,
  '. Linkia toorlugu isissutissamik toqqaagit, taava eqimattanut isissaatit: ',
  group,
  '.',
]);

// ---- invitations.alreadyMember ----
// da (upstream, compiled): (group) => `Du er allerede medlem af ${group}`
// en (upstream, compiled): (group) => `You're already a member of ${group}`
// kl (upstream, compiled): (group) => `Uani ilaasortaareerputit: ${group}`
String _daAlreadyMember(String group) => 'Du er allerede medlem af $group';
String _enAlreadyMember(String group) => "You're already a member of $group";
String _klAlreadyMember(String group) => 'Uani ilaasortaareerputit: $group';

// ---- invitations.joinGroup ----
// da (upstream, compiled): (group) => `Bliv medlem af ${group}`
// en (upstream, compiled): (group) => `Join ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} ilaasortanngorit`
String _daJoinGroup(String group) => 'Bliv medlem af $group';
String _enJoinGroup(String group) => 'Join $group';
String _klJoinGroup(String group) =>
    '${klCase(group, '-mut', '-imut')} ilaasortanngorit';

// ---- invitations.signedInAs ----
// da (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Du er logget ind som ", name, "." ] })
// en (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "You're signed in as ", name, "." ] })
// kl (upstream, compiled): (name) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Isersimavutit: ", name, "." ] })
RichMsg _daSignedInAs(RichSpan name) =>
    _rich(['Du er logget ind som ', name, '.']);
RichMsg _enSignedInAs(RichSpan name) =>
    _rich(["You're signed in as ", name, '.']);
RichMsg _klSignedInAs(RichSpan name) => _rich(['Isersimavutit: ', name, '.']);

// ---- invitations.invitedToTheta ----
// da (upstream, compiled): (name) => `${name} har inviteret dig til Theta`
// en (upstream, compiled): (name) => `${name} has invited you to Theta`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} Theta-mut qaaqquvaatit`
String _daInvitedToTheta(String name) => '$name har inviteret dig til Theta';
String _enInvitedToTheta(String name) => '$name has invited you to Theta';
String _klInvitedToTheta(String name) =>
    '${klCase(name, '-p', '-ip')} Theta-mut qaaqquvaatit';

// ---- invitations.recommends ----
// da (upstream, compiled): (name) => `${name} anbefaler disse grupper`
// en (upstream, compiled): (name) => `${name} recommends these groups`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} eqimattat makku inassutigai`
String _daRecommends(String name) => '$name anbefaler disse grupper';
String _enRecommends(String name) => '$name recommends these groups';
String _klRecommends(String name) =>
    '${klCase(name, '-p', '-ip')} eqimattat makku inassutigai';

// ---- invitations.emailSentTheta ----
// da (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Vi har sendt en e-mail til ", email, ". F\xF8lg linket i den for at v\xE6lge en adgangskode." ] })
// en (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "We've sent an email to ", email, ". Follow the link in it to choose a password." ] })
// kl (upstream, compiled): (email) => /* @__PURE__ */ (0, import_jsx_runtime.jsxs)(import_jsx_runtime.Fragment, { children: [ "Uunga e-mail nassiupparput: ", email, ". Linkia toorlugu isissutissamik toqqaagit." ] })
RichMsg _daEmailSentTheta(RichSpan email) => _rich([
  'Vi har sendt en e-mail til ',
  email,
  '. Følg linket i den for at vælge en adgangskode.',
]);
RichMsg _enEmailSentTheta(RichSpan email) => _rich([
  "We've sent an email to ",
  email,
  '. Follow the link in it to choose a password.',
]);
RichMsg _klEmailSentTheta(RichSpan email) => _rich([
  'Uunga e-mail nassiupparput: ',
  email,
  '. Linkia toorlugu isissutissamik toqqaagit.',
]);

// ---- invitations.applyTo ----
// da (upstream, compiled): (group) => `Ans\xF8g om at blive medlem af ${group}`
// en (upstream, compiled): (group) => `Apply to join ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mut", "-imut")} ilaasortanngornissamut qinnuteqarit`
String _daApplyTo(String group) => 'Ansøg om at blive medlem af $group';
String _enApplyTo(String group) => 'Apply to join $group';
String _klApplyTo(String group) =>
    '${klCase(group, '-mut', '-imut')} ilaasortanngornissamut qinnuteqarit';

// ---- invitations.joinedGroup ----
// da (upstream, compiled): (group) => `Du er nu medlem af ${group}`
// en (upstream, compiled): (group) => `You're now a member of ${group}`
// kl (upstream, compiled): (group) => `Maanna ${klCase(group, "-mut", "-imut")} ilaasortanngorputit`
String _daJoinedGroup(String group) => 'Du er nu medlem af $group';
String _enJoinedGroup(String group) => "You're now a member of $group";
String _klJoinedGroup(String group) =>
    'Maanna ${klCase(group, '-mut', '-imut')} ilaasortanngorputit';

// ---- invitations.requestSentTo ----
// da (upstream, compiled): (group) => `Din anmodning til ${group} er sendt`
// en (upstream, compiled): (group) => `Your request to ${group} has been sent`
// kl (upstream, compiled): (group) => `Qinnuteqaatit ${klCase(group, "-mut", "-imut")} nassiunneqarpoq`
String _daRequestSentTo(String group) => 'Din anmodning til $group er sendt';
String _enRequestSentTo(String group) => 'Your request to $group has been sent';
String _klRequestSentTo(String group) =>
    'Qinnuteqaatit ${klCase(group, '-mut', '-imut')} nassiunneqarpoq';

/// A JSX fragment as a [RichMsg]: strings become plain text spans.
RichMsg _rich(List<Object> parts) =>
    RichMsg([for (final p in parts) p is RichSpan ? p : RichSpan.text('$p')]);
