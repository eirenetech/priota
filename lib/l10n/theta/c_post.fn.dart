// HAND-WRITTEN Dart ports of the function messages in cPost.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file. Port each TODO from the upstream TypeScript (the compiled source
// is in the comment above it), and tighten its typedef: parameter types, and
// the return type for a sentence with a link or bold word in it.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_post.dart';

typedef CPostBroadcastFromFn = String Function(Object? a0);
typedef CPostFromGroupFn = String Function(Object? a0);
typedef CPostPostByFn = String Function(Object? a0);
typedef CPostPostByTitledFn = String Function(Object? a0, Object? a1);
typedef CPostSharedPostByFn = String Function(Object? a0);
typedef CPostCommentsFn = String Function(Object? a0);
typedef CPostPostActionsFn = String Function(Object? a0);
typedef CPostSendToNameFn = String Function(Object? a0);
typedef CPostSentToFn = String Function(Object? a0);
typedef CPostSentToManyFn = String Function(Object? a0);

// ---- cPost.broadcastFrom ----
// da (upstream, compiled): (group) => `Massepost fra ${group}`
// en (upstream, compiled): (group) => `Broadcast from ${group}`
// kl (upstream, compiled): (group) => `${group}: ataatsikkut nassiussaq`
String _daBroadcastFrom(Object? a0) => todoMessage('cPost.broadcastFrom', [a0]);
String _enBroadcastFrom(Object? a0) => todoMessage('cPost.broadcastFrom', [a0]);
String _klBroadcastFrom(Object? a0) => todoMessage('cPost.broadcastFrom', [a0]);

// ---- cPost.fromGroup ----
// da (upstream, compiled): (group) => `Fra ${group}`
// en (upstream, compiled): (group) => `From ${group}`
// kl (upstream, compiled): (group) => `${klCase(group, "-mit", "-imit")}`
String _daFromGroup(Object? a0) => todoMessage('cPost.fromGroup', [a0]);
String _enFromGroup(Object? a0) => todoMessage('cPost.fromGroup', [a0]);
String _klFromGroup(Object? a0) => todoMessage('cPost.fromGroup', [a0]);

// ---- cPost.postBy ----
// da (upstream, compiled): (name) => `Opslag af ${name}`
// en (upstream, compiled): (name) => `Post by ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-p", "-ip")} allagarsiussaa`
String _daPostBy(Object? a0) => todoMessage('cPost.postBy', [a0]);
String _enPostBy(Object? a0) => todoMessage('cPost.postBy', [a0]);
String _klPostBy(Object? a0) => todoMessage('cPost.postBy', [a0]);

// ---- cPost.postByTitled ----
// da (upstream, compiled): (name, title) => title ? `Opslag af ${name}: ${title}` : `Opslag af ${name}`
// en (upstream, compiled): (name, title) => title ? `Post by ${name}: ${title}` : `Post by ${name}`
// kl (upstream, compiled): (name, title) => title ? `${klCase(name, "-p", "-ip")} allagarsiussaa: ${title}` : `${klCase(name, "-p", "-ip")} allagarsiussaa`
String _daPostByTitled(Object? a0, Object? a1) => todoMessage('cPost.postByTitled', [a0, a1]);
String _enPostByTitled(Object? a0, Object? a1) => todoMessage('cPost.postByTitled', [a0, a1]);
String _klPostByTitled(Object? a0, Object? a1) => todoMessage('cPost.postByTitled', [a0, a1]);

// ---- cPost.sharedPostBy ----
// da (upstream, compiled): (name) => `${name} delte et opslag`
// en (upstream, compiled): (name) => `${name} shared a post`
// kl (upstream, compiled): (name) => `${name} allagarsiussamik siammarterivoq`
String _daSharedPostBy(Object? a0) => todoMessage('cPost.sharedPostBy', [a0]);
String _enSharedPostBy(Object? a0) => todoMessage('cPost.sharedPostBy', [a0]);
String _klSharedPostBy(Object? a0) => todoMessage('cPost.sharedPostBy', [a0]);

// ---- cPost.comments ----
// da (upstream, compiled): (n) => `${n} kommentar${n !== 1 ? "er" : ""}`
// en (upstream, compiled): (n) => n === 1 ? "1 comment" : `${n} comments`
// kl (upstream, compiled): (n) => n === 1 ? "oqaaseqaat 1" : `oqaaseqaatit ${n}`
String _daComments(Object? a0) => todoMessage('cPost.comments', [a0]);
String _enComments(Object? a0) => todoMessage('cPost.comments', [a0]);
String _klComments(Object? a0) => todoMessage('cPost.comments', [a0]);

// ---- cPost.postActions ----
// da (upstream, compiled): (name) => `Handlinger for opslag fra ${name}`
// en (upstream, compiled): (name) => `Actions for the post from ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-mi", "-imi")} allagarsiussaq pillugu iliuutsit`
String _daPostActions(Object? a0) => todoMessage('cPost.postActions', [a0]);
String _enPostActions(Object? a0) => todoMessage('cPost.postActions', [a0]);
String _klPostActions(Object? a0) => todoMessage('cPost.postActions', [a0]);

// ---- cPost.sendToName ----
// da (upstream, compiled): (name) => `Send til ${name}`
// en (upstream, compiled): (name) => `Send to ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-mut", "-imut")} nassiuguk`
String _daSendToName(Object? a0) => todoMessage('cPost.sendToName', [a0]);
String _enSendToName(Object? a0) => todoMessage('cPost.sendToName', [a0]);
String _klSendToName(Object? a0) => todoMessage('cPost.sendToName', [a0]);

// ---- cPost.sentTo ----
// da (upstream, compiled): (name) => `Sendt til ${name}`
// en (upstream, compiled): (name) => `Sent to ${name}`
// kl (upstream, compiled): (name) => `${klCase(name, "-mut", "-imut")} nassiunneqarpoq`
String _daSentTo(Object? a0) => todoMessage('cPost.sentTo', [a0]);
String _enSentTo(Object? a0) => todoMessage('cPost.sentTo', [a0]);
String _klSentTo(Object? a0) => todoMessage('cPost.sentTo', [a0]);

// ---- cPost.sentToMany ----
// da (upstream, compiled): (n) => `Sendt til ${n} personer`
// en (upstream, compiled): (n) => `Sent to ${n} people`
// kl (upstream, compiled): (n) => `Inunnut ${n}-nut nassiunneqarpoq`
String _daSentToMany(Object? a0) => todoMessage('cPost.sentToMany', [a0]);
String _enSentToMany(Object? a0) => todoMessage('cPost.sentToMany', [a0]);
String _klSentToMany(Object? a0) => todoMessage('cPost.sentToMany', [a0]);
