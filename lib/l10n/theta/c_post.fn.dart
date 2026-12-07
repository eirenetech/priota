// HAND-WRITTEN Dart ports of the function messages in cPost.ts
// (osogdata/theta, AGPL-3.0, © Os & Data FMBA). The import never overwrites
// this file.
// ignore_for_file: unused_element, non_constant_identifier_names

part of 'c_post.dart';

typedef CPostBroadcastFromFn = String Function(String group);
typedef CPostFromGroupFn = String Function(String group);
typedef CPostPostByFn = String Function(String name);
typedef CPostPostByTitledFn = String Function(String name, String? title);
typedef CPostSharedPostByFn = String Function(String name);
typedef CPostCommentsFn = String Function(num n);
typedef CPostPostActionsFn = String Function(String name);
typedef CPostSendToNameFn = String Function(String name);
typedef CPostSentToFn = String Function(String name);
typedef CPostSentToManyFn = String Function(num n);

bool _has(String? s) => s != null && s.isNotEmpty;

// ---- cPost.broadcastFrom ----
String _daBroadcastFrom(String group) => 'Massepost fra $group';
String _enBroadcastFrom(String group) => 'Broadcast from $group';
String _klBroadcastFrom(String group) => '$group: ataatsikkut nassiussaq';

// ---- cPost.fromGroup ----
String _daFromGroup(String group) => 'Fra $group';
String _enFromGroup(String group) => 'From $group';
String _klFromGroup(String group) => klCase(group, '-mit', '-imit');

// ---- cPost.postBy ----
String _daPostBy(String name) => 'Opslag af $name';
String _enPostBy(String name) => 'Post by $name';
String _klPostBy(String name) => '${klCase(name, '-p', '-ip')} allagarsiussaa';

// ---- cPost.postByTitled ----
String _daPostByTitled(String name, String? title) =>
    _has(title) ? 'Opslag af $name: $title' : 'Opslag af $name';
String _enPostByTitled(String name, String? title) =>
    _has(title) ? 'Post by $name: $title' : 'Post by $name';
String _klPostByTitled(String name, String? title) => _has(title)
    ? '${klCase(name, '-p', '-ip')} allagarsiussaa: $title'
    : '${klCase(name, '-p', '-ip')} allagarsiussaa';

// ---- cPost.sharedPostBy ----
String _daSharedPostBy(String name) => '$name delte et opslag';
String _enSharedPostBy(String name) => '$name shared a post';
String _klSharedPostBy(String name) => '$name allagarsiussamik siammarterivoq';

// ---- cPost.comments ----
String _daComments(num n) => '$n kommentar${n != 1 ? 'er' : ''}';
String _enComments(num n) => n == 1 ? '1 comment' : '$n comments';
String _klComments(num n) => n == 1 ? 'oqaaseqaat 1' : 'oqaaseqaatit $n';

// ---- cPost.postActions ----
String _daPostActions(String name) => 'Handlinger for opslag fra $name';
String _enPostActions(String name) => 'Actions for the post from $name';
String _klPostActions(String name) =>
    '${klCase(name, '-mi', '-imi')} allagarsiussaq pillugu iliuutsit';

// ---- cPost.sendToName ----
String _daSendToName(String name) => 'Send til $name';
String _enSendToName(String name) => 'Send to $name';
String _klSendToName(String name) =>
    '${klCase(name, '-mut', '-imut')} nassiuguk';

// ---- cPost.sentTo ----
String _daSentTo(String name) => 'Sendt til $name';
String _enSentTo(String name) => 'Sent to $name';
String _klSentTo(String name) =>
    '${klCase(name, '-mut', '-imut')} nassiunneqarpoq';

// ---- cPost.sentToMany ----
String _daSentToMany(num n) => 'Sendt til $n personer';
String _enSentToMany(num n) => 'Sent to $n people';
String _klSentToMany(num n) => 'Inunnut $n-nut nassiunneqarpoq';
