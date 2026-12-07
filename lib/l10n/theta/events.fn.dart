// HAND-WRITTEN Dart ports of the function messages in events.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'events.dart';

typedef EventsSeatsFn = String Function(Object? a0, Object? a1);
typedef EventsAlsoJoinGroupFn = String Function(Object? a0);
typedef EventsAlsoAskToJoinGroupFn = String Function(Object? a0);
typedef EventsGoingTabFn = String Function(Object? a0);
typedef EventsInterestedTabFn = String Function(Object? a0);
typedef EventsDiscussionPostsFn = String Function(Object? a0);
typedef EventsDiscussionTitleFn = String Function(Object? a0);

// ---- events.seats ----
// da (upstream, compiled): (going, capacity) => `${going} / ${capacity} pladser`
// en (upstream, compiled): (going, capacity) => `${going} / ${capacity} places`
// kl (upstream, compiled): (going, capacity) => `inissat ${going} / ${capacity}`
String _daSeats(Object? a0, Object? a1) => todoMessage('events.seats', [a0, a1]);
String _enSeats(Object? a0, Object? a1) => todoMessage('events.seats', [a0, a1]);
String _klSeats(Object? a0, Object? a1) => todoMessage('events.seats', [a0, a1]);

// ---- events.alsoJoinGroup ----
// da (upstream, compiled): (group) => `Bliv ogs\xE5 medlem af ${group}`
// en (upstream, compiled): (group) => `Also join ${group}`
// kl (upstream, compiled): (group) => `Aamma ${klCase(group, "-mut", "-imut")} ilaasortanngorit`
String _daAlsoJoinGroup(Object? a0) => todoMessage('events.alsoJoinGroup', [a0]);
String _enAlsoJoinGroup(Object? a0) => todoMessage('events.alsoJoinGroup', [a0]);
String _klAlsoJoinGroup(Object? a0) => todoMessage('events.alsoJoinGroup', [a0]);

// ---- events.alsoAskToJoinGroup ----
// da (upstream, compiled): (group) => `Anmod ogs\xE5 om at blive medlem af ${group}`
// en (upstream, compiled): (group) => `Also ask to join ${group}`
// kl (upstream, compiled): (group) => `Aamma ${klCase(group, "-mut", "-imut")} ilaasortanngornissamut qinnuteqarit`
String _daAlsoAskToJoinGroup(Object? a0) => todoMessage('events.alsoAskToJoinGroup', [a0]);
String _enAlsoAskToJoinGroup(Object? a0) => todoMessage('events.alsoAskToJoinGroup', [a0]);
String _klAlsoAskToJoinGroup(Object? a0) => todoMessage('events.alsoAskToJoinGroup', [a0]);

// ---- events.goingTab ----
// da (upstream, compiled): (n) => `Deltagere (${n})`
// en (upstream, compiled): (n) => `Attendees (${n})`
// kl (upstream, compiled): (n) => `Peqataasut (${n})`
String _daGoingTab(Object? a0) => todoMessage('events.goingTab', [a0]);
String _enGoingTab(Object? a0) => todoMessage('events.goingTab', [a0]);
String _klGoingTab(Object? a0) => todoMessage('events.goingTab', [a0]);

// ---- events.interestedTab ----
// da (upstream, compiled): (n) => `Interesserede (${n})`
// en (upstream, compiled): (n) => `Interested (${n})`
// kl (upstream, compiled): (n) => `Soqutiginnittut (${n})`
String _daInterestedTab(Object? a0) => todoMessage('events.interestedTab', [a0]);
String _enInterestedTab(Object? a0) => todoMessage('events.interestedTab', [a0]);
String _klInterestedTab(Object? a0) => todoMessage('events.interestedTab', [a0]);

// ---- events.discussionPosts ----
// da (upstream, compiled): (count) => `\xB7 ${count} opslag`
// en (upstream, compiled): (count) => `\xB7 ${count} ${count === "1" ? "post" : "posts"}`
// kl (upstream, compiled): (count) => `\xB7 ${count === "1" ? "allagarsiussaq" : "allagarsiussat"} ${count}`
String _daDiscussionPosts(Object? a0) => todoMessage('events.discussionPosts', [a0]);
String _enDiscussionPosts(Object? a0) => todoMessage('events.discussionPosts', [a0]);
String _klDiscussionPosts(Object? a0) => todoMessage('events.discussionPosts', [a0]);

// ---- events.discussionTitle ----
// da (upstream, compiled): (event) => `Diskussion \u2014 ${event}`
// en (upstream, compiled): (event) => `Discussion \u2014 ${event}`
// kl (upstream, compiled): (event) => `Oqallinneq \u2014 ${event}`
String _daDiscussionTitle(Object? a0) => todoMessage('events.discussionTitle', [a0]);
String _enDiscussionTitle(Object? a0) => todoMessage('events.discussionTitle', [a0]);
String _klDiscussionTitle(Object? a0) => todoMessage('events.discussionTitle', [a0]);
