// HAND-WRITTEN Dart ports of the function messages in events.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'events.dart';

typedef EventsSeatsFn = String Function(num going, num capacity);
typedef EventsAlsoJoinGroupFn = String Function(String group);
typedef EventsAlsoAskToJoinGroupFn = String Function(String group);
typedef EventsGoingTabFn = String Function(num n);
typedef EventsInterestedTabFn = String Function(num n);
typedef EventsDiscussionPostsFn = String Function(String count);
typedef EventsDiscussionTitleFn = String Function(String event);

// ---- events.seats ----
// da (upstream, compiled): (going, capacity) => `${going} / ${capacity} pladser`
// en (upstream, compiled): (going, capacity) => `${going} / ${capacity} places`
// kl (upstream, compiled): (going, capacity) => `inissat ${going} / ${capacity}`
String _daSeats(num going, num capacity) => "$going / $capacity pladser";
String _enSeats(num going, num capacity) => "$going / $capacity places";
String _klSeats(num going, num capacity) => "inissat $going / $capacity";

// ---- events.alsoJoinGroup ----
// da (upstream, compiled): (group) => `Bliv ogs\xE5 medlem af ${group}`
// en (upstream, compiled): (group) => `Also join ${group}`
// kl (upstream, compiled): (group) => `Aamma ${klCase(group, "-mut", "-imut")} ilaasortanngorit`
String _daAlsoJoinGroup(String group) => "Bliv også medlem af $group";
String _enAlsoJoinGroup(String group) => "Also join $group";
String _klAlsoJoinGroup(String group) =>
    "Aamma ${klCase(group, "-mut", "-imut")} ilaasortanngorit";

// ---- events.alsoAskToJoinGroup ----
// da (upstream, compiled): (group) => `Anmod ogs\xE5 om at blive medlem af ${group}`
// en (upstream, compiled): (group) => `Also ask to join ${group}`
// kl (upstream, compiled): (group) => `Aamma ${klCase(group, "-mut", "-imut")} ilaasortanngornissamut qinnuteqarit`
String _daAlsoAskToJoinGroup(String group) =>
    "Anmod også om at blive medlem af $group";
String _enAlsoAskToJoinGroup(String group) => "Also ask to join $group";
String _klAlsoAskToJoinGroup(String group) =>
    "Aamma ${klCase(group, "-mut", "-imut")} ilaasortanngornissamut qinnuteqarit";

// ---- events.goingTab ----
// da (upstream, compiled): (n) => `Deltagere (${n})`
// en (upstream, compiled): (n) => `Attendees (${n})`
// kl (upstream, compiled): (n) => `Peqataasut (${n})`
String _daGoingTab(num n) => "Deltagere ($n)";
String _enGoingTab(num n) => "Attendees ($n)";
String _klGoingTab(num n) => "Peqataasut ($n)";

// ---- events.interestedTab ----
// da (upstream, compiled): (n) => `Interesserede (${n})`
// en (upstream, compiled): (n) => `Interested (${n})`
// kl (upstream, compiled): (n) => `Soqutiginnittut (${n})`
String _daInterestedTab(num n) => "Interesserede ($n)";
String _enInterestedTab(num n) => "Interested ($n)";
String _klInterestedTab(num n) => "Soqutiginnittut ($n)";

// ---- events.discussionPosts ----
// da (upstream, compiled): (count) => `\xB7 ${count} opslag`
// en (upstream, compiled): (count) => `\xB7 ${count} ${count === "1" ? "post" : "posts"}`
// kl (upstream, compiled): (count) => `\xB7 ${count === "1" ? "allagarsiussaq" : "allagarsiussat"} ${count}`
String _daDiscussionPosts(String count) => "· $count opslag";
String _enDiscussionPosts(String count) =>
    "· $count ${count == "1" ? "post" : "posts"}";
String _klDiscussionPosts(String count) =>
    "· ${count == "1" ? "allagarsiussaq" : "allagarsiussat"} $count";

// ---- events.discussionTitle ----
// da (upstream, compiled): (event) => `Diskussion \u2014 ${event}`
// en (upstream, compiled): (event) => `Discussion \u2014 ${event}`
// kl (upstream, compiled): (event) => `Oqallinneq \u2014 ${event}`
String _daDiscussionTitle(String event) => "Diskussion — $event";
String _enDiscussionTitle(String event) => "Discussion — $event";
String _klDiscussionTitle(String event) => "Oqallinneq — $event";
