// Models for the group administration endpoints (.upstream/theta/backend/openapi.json).
// Parsed defensively like lib/core/api/models.dart: a field the server
// leaves out never breaks a page.

import 'package:priota/core/api/models.dart';

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;
int? _intOrNull(Object? v) => v is num ? v.toInt() : null;
bool _bool(Object? v) => v == true;
String? _str(Object? v) => v is String ? v : null;
Json _map(Object? v) => v is Json ? v : const {};
DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;
List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.whereType<Json>().map(parse).toList() : <T>[];
Map<String, bool> _can(Object? v) => {
  if (v is Json)
    for (final e in v.entries)
      if (e.value is bool) e.key: e.value as bool,
};
UserSummary? _user(Object? v) => v is Json ? UserSummary.fromJson(v) : null;

/// The parts of the group document (`Group`) the admin pages read that the
/// core [Group] model does not parse: read from [Group.raw].
extension GroupAdminFields on Group {
  int get depth => _int(raw['depth'], 1);
  int get subGroupCount => _int(raw['subGroupCount']);
  bool get isSubGroup => depth > 1;

  /// `open` or `members_only`; null for a top-level group.
  String? get audience => _str(raw['audience']);
  String get moderationMode => _str(raw['moderationMode']) ?? 'flag_mode';
  bool get allowAnonymousPosts => _bool(raw['allowAnonymousPosts']);
  bool get allowPublicPosts => _bool(raw['allowPublicPosts']);
  bool get sharePostsInChat => _bool(raw['sharePostsInChat']);
  bool get shareEventsInChat => _bool(raw['shareEventsInChat']);
  bool get customEmojisEnabled => _bool(raw['customEmojisEnabled']);
  String get customEmojisWhoCanAdd =>
      _str(raw['customEmojisWhoCanAdd']) ?? 'members';
  String get documentsWhoCanUpload =>
      _str(raw['documentsWhoCanUpload']) ?? 'members';
  String get whoCanInvite => _str(raw['whoCanInvite']) ?? 'members';
  List<String> get hiddenTabs => [
    for (final t in (raw['hiddenTabs'] as List?) ?? const [])
      if (t is String) t,
  ];
  List<String> get applicationQuestions => [
    for (final q in (raw['applicationQuestions'] as List?) ?? const [])
      if (q is String) q,
  ];
  List<Json> get sidebarCards => [
    for (final c in (raw['sidebarCards'] as List?) ?? const [])
      if (c is Json) c,
  ];
  String? get baseLocation => _str(raw['baseLocation']);
  GeoPoint? get point =>
      raw['point'] is Json ? GeoPoint.fromJson(raw['point'] as Json) : null;
  List<GroupAncestor> get ancestors =>
      _list(raw['ancestors'], GroupAncestor.fromJson);

  /// The ancestor one level up, or null.
  GroupAncestor? get directParent {
    for (final a in ancestors) {
      if (a.depth == depth - 1) return a;
    }
    return null;
  }

  /// Requests, flags and spam reports waiting for this viewer; null for a
  /// viewer who may not work those queues.
  PendingCounts? get pendingCounts => raw['pendingCounts'] is Json
      ? PendingCounts.fromJson(raw['pendingCounts'] as Json)
      : null;
  bool get viewerIsInheritedAdmin {
    final vm = raw['viewerMembership'];
    return vm is Json && vm['isInherited'] == true;
  }

  bool get hasViewerMembership => raw['viewerMembership'] is Json;
}

class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  factory GeoPoint.fromJson(Json j) => GeoPoint(
    (j['lat'] as num?)?.toDouble() ?? 0,
    (j['lng'] as num?)?.toDouble() ?? 0,
  );
  final double lat;
  final double lng;
  Json toJson() => {'lat': lat, 'lng': lng};

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lat == lat && other.lng == lng;
  @override
  int get hashCode => Object.hash(lat, lng);
}

class GroupAncestor {
  GroupAncestor({
    required this.id,
    required this.slug,
    required this.name,
    required this.depth,
  });
  factory GroupAncestor.fromJson(Json j) => GroupAncestor(
    id: _int(j['id']),
    slug: _str(j['slug']) ?? '${j['id']}',
    name: _str(j['name']) ?? '',
    depth: _int(j['depth']),
  );
  final int id;
  final String slug;
  final String name;
  final int depth;
}

class PendingCounts {
  PendingCounts({
    required this.requests,
    required this.flags,
    required this.spamReports,
  });
  factory PendingCounts.fromJson(Json j) => PendingCounts(
    requests: _int(j['requests']),
    flags: _int(j['flags']),
    spamReports: _int(j['spamReports']),
  );
  final int requests;
  final int flags;
  final int spamReports;
}

/// `Membership`: one person's row in a group, with what the viewer may do
/// to it (`can`).
class Membership {
  Membership({
    required this.raw,
    required this.can,
    this.id,
    required this.user,
    required this.role,
    required this.status,
    this.isInherited = false,
    this.createdAt,
    this.applicationAnswers = const {},
    this.banReason,
    this.bannedUntil,
    this.suspendedUntil,
    this.suspensionReason,
    this.notifyOnFlags = true,
    this.viaEventId,
    this.viaEventTitle,
    this.joinedViaGroupName,
    this.joinedViaInviterName,
  });

  factory Membership.fromJson(Json j) {
    final answers = j['applicationAnswers'];
    final via = j['viaEvent'];
    final joined = j['joinedVia'];
    final joinedGroup = joined is Json ? _map(joined['group']) : null;
    final inviter = joined is Json ? joined['invitedBy'] : null;
    return Membership(
      raw: j,
      can: _can(j['can']),
      id: _intOrNull(j['id']),
      user: UserSummary.fromJson(_map(j['user'])),
      role: _str(j['role']) ?? 'member',
      status: _str(j['status']) ?? 'active',
      isInherited: _bool(j['isInherited']),
      createdAt: _date(j['createdAt']),
      applicationAnswers: {
        if (answers is Json)
          for (final e in answers.entries)
            if (e.value != null) e.key: '${e.value}',
      },
      banReason: _str(j['banReason']),
      bannedUntil: _date(j['bannedUntil']),
      suspendedUntil: _date(j['suspendedUntil']),
      suspensionReason: _str(j['suspensionReason']),
      notifyOnFlags: j['notifyOnFlags'] is bool
          ? j['notifyOnFlags'] as bool
          : true,
      viaEventId: via is Json ? _intOrNull(via['id']) : null,
      viaEventTitle: via is Json ? _str(via['title']) : null,
      joinedViaGroupName: joinedGroup == null
          ? null
          : _str(joinedGroup['name']),
      joinedViaInviterName: inviter is Json ? _str(inviter['name']) : null,
    );
  }

  final Json raw;
  final Map<String, bool> can;
  final int? id;
  final UserSummary user;
  final String role;
  final String status;
  final bool isInherited;
  final DateTime? createdAt;
  final Map<String, String> applicationAnswers;
  final String? banReason;
  final DateTime? bannedUntil;
  final DateTime? suspendedUntil;
  final String? suspensionReason;
  final bool notifyOnFlags;
  final int? viaEventId;
  final String? viaEventTitle;
  final String? joinedViaGroupName;
  final String? joinedViaInviterName;

  bool get hasJoinedVia => raw['joinedVia'] is Json;
}

/// `GroupRuleRef` / `GroupRule`.
class GroupRule {
  GroupRule({
    required this.id,
    required this.position,
    required this.title,
    this.body,
    this.can = const {},
  });
  factory GroupRule.fromJson(Json j) => GroupRule(
    id: _int(j['id']),
    position: _int(j['position']),
    title: _str(j['title']) ?? '',
    body: _str(j['body']),
    can: _can(j['can']),
  );
  final int id;
  final int position;
  final String title;
  final String? body;
  final Map<String, bool> can;
}

/// `Flag`: one report in the moderation queue.
class Flag {
  Flag({
    required this.raw,
    required this.id,
    required this.status,
    this.reason,
    this.reportedBy,
    this.isAutomatic = false,
    this.reviewedBy,
    this.reviewNote,
    this.reviewedAt,
    this.createdAt,
    this.content,
    this.reportedCopy,
    this.rule,
    this.reportedRule,
    this.can = const {},
  });

  factory Flag.fromJson(Json j) => Flag(
    raw: j,
    id: _int(j['id']),
    status: _str(j['status']) ?? 'pending',
    reason: _str(j['reason']),
    reportedBy: _user(j['reportedBy']),
    isAutomatic: _bool(j['isAutomatic']),
    reviewedBy: _user(j['reviewedBy']),
    reviewNote: _str(j['reviewNote']),
    reviewedAt: _date(j['reviewedAt']),
    createdAt: _date(j['createdAt']),
    content: j['content'] is Json ? j['content'] as Json : null,
    reportedCopy: j['reportedCopy'] is Json ? j['reportedCopy'] as Json : null,
    rule: j['rule'] is Json ? GroupRule.fromJson(j['rule'] as Json) : null,
    reportedRule: j['reportedRule'] is Json
        ? GroupRule.fromJson(j['reportedRule'] as Json)
        : null,
    can: _can(j['can']),
  );

  final Json raw;
  final int id;
  final String status;
  final String? reason;
  final UserSummary? reportedBy;
  final bool isAutomatic;
  final UserSummary? reviewedBy;
  final String? reviewNote;
  final DateTime? reviewedAt;
  final DateTime? createdAt;

  /// `FlaggedContent`: `{state: post|comment|removed, …}`.
  final Json? content;

  /// `ReportedCopy`: what was reported, when it has since changed.
  final Json? reportedCopy;
  final GroupRule? rule;
  final GroupRule? reportedRule;
  final Map<String, bool> can;
}

class BannedWord {
  BannedWord({required this.id, required this.word, this.can = const {}});
  factory BannedWord.fromJson(Json j) => BannedWord(
    id: _int(j['id']),
    word: _str(j['word']) ?? '',
    can: _can(j['can']),
  );
  final int id;
  final String word;
  final Map<String, bool> can;
}

class DmReportMessage {
  DmReportMessage({
    this.createdAt,
    required this.text,
    this.pictureDescriptions = const [],
  });
  factory DmReportMessage.fromJson(Json j) => DmReportMessage(
    createdAt: _date(j['createdAt']),
    text: _str(j['text']) ?? '',
    pictureDescriptions: [
      for (final p in (j['pictureDescriptions'] as List?) ?? const [])
        if (p is String) p,
    ],
  );
  final DateTime? createdAt;
  final String text;
  final List<String> pictureDescriptions;
}

/// `DmReport`: a reported direct message, in the group's spam queue.
class DmReport {
  DmReport({
    required this.id,
    required this.status,
    this.createdAt,
    this.reason,
    this.reportedUser,
    this.reportedBy,
    this.messages = const [],
    this.handledBy,
    this.handledAt,
    this.note,
    this.can = const {},
  });
  factory DmReport.fromJson(Json j) => DmReport(
    id: _int(j['id']),
    status: _str(j['status']) ?? 'pending',
    createdAt: _date(j['createdAt']),
    reason: _str(j['reason']),
    reportedUser: _user(j['reportedUser']),
    reportedBy: _user(j['reportedBy']),
    messages: _list(j['messages'], DmReportMessage.fromJson),
    handledBy: _user(j['handledBy']),
    handledAt: _date(j['handledAt']),
    note: _str(j['note']),
    can: _can(j['can']),
  );
  final int id;
  final String status;
  final DateTime? createdAt;
  final String? reason;
  final UserSummary? reportedUser;
  final UserSummary? reportedBy;
  final List<DmReportMessage> messages;
  final UserSummary? handledBy;
  final DateTime? handledAt;
  final String? note;
  final Map<String, bool> can;
}

class BotTool {
  BotTool({required this.name, required this.label, required this.description});
  factory BotTool.fromJson(Json j) => BotTool(
    name: _str(j['name']) ?? '',
    label: _str(j['label']) ?? '',
    description: _str(j['description']) ?? '',
  );
  final String name;
  final String label;
  final String description;
}

class GroupBot {
  GroupBot({
    required this.configured,
    required this.enabled,
    this.user,
    this.persona,
    this.tools = const [],
  });
  factory GroupBot.fromJson(Json j) => GroupBot(
    configured: _bool(j['configured']),
    enabled: _bool(j['enabled']),
    user: _user(j['user']),
    persona: _str(j['persona']),
    tools: _list(j['tools'], BotTool.fromJson),
  );
  final bool configured;
  final bool enabled;
  final UserSummary? user;
  final String? persona;
  final List<BotTool> tools;
}

class GroupBotTrace {
  GroupBotTrace({
    required this.id,
    required this.kind,
    required this.succeeded,
    this.createdAt,
    this.transcript,
  });
  factory GroupBotTrace.fromJson(Json j) => GroupBotTrace(
    id: _int(j['id']),
    kind: _str(j['kind']) ?? '',
    succeeded: _bool(j['succeeded']),
    createdAt: _date(j['createdAt']),
    transcript: j['transcript'],
  );
  final int id;
  final String kind;
  final bool succeeded;
  final DateTime? createdAt;
  final Object? transcript;
}

/// `Invite` / `InviteCreated`.
class Invite {
  Invite({
    required this.id,
    this.email,
    this.user,
    this.createdAt,
    this.alsoJoins = const [],
  });
  factory Invite.fromJson(Json j) => Invite(
    id: _int(j['id']),
    email: _str(j['email']),
    user: _user(j['user']),
    createdAt: _date(j['createdAt']),
    alsoJoins: [
      for (final g in (j['alsoJoins'] as List?) ?? const [])
        if (g is Json && g['name'] is String) g['name'] as String,
    ],
  );
  final int id;
  final String? email;
  final UserSummary? user;
  final DateTime? createdAt;

  /// Names of the groups above that the invitee joins too.
  final List<String> alsoJoins;
}

class GroupInviteLink {
  GroupInviteLink({
    required this.id,
    required this.joinCount,
    this.alsoJoins = const [],
  });
  factory GroupInviteLink.fromJson(Json j) => GroupInviteLink(
    id: _int(j['id']),
    joinCount: _int(j['joinCount']),
    alsoJoins: [
      for (final g in (j['alsoJoins'] as List?) ?? const [])
        if (g is Json && g['name'] is String) g['name'] as String,
    ],
  );
  final int id;
  final int joinCount;
  final List<String> alsoJoins;
}

class Broadcast {
  Broadcast({
    required this.id,
    this.title,
    required this.bodyMarkdown,
    required this.status,
    required this.targetCount,
    required this.createdCount,
    this.sentBy,
    this.createdAt,
  });
  factory Broadcast.fromJson(Json j) => Broadcast(
    id: _int(j['id']),
    title: _str(j['title']),
    bodyMarkdown: _str(j['bodyMarkdown']) ?? '',
    status: _str(j['status']) ?? 'pending',
    targetCount: _int(j['targetCount']),
    createdCount: _int(j['createdCount']),
    sentBy: _user(j['sentBy']),
    createdAt: _date(j['createdAt']),
  );
  final int id;
  final String? title;
  final String bodyMarkdown;
  final String status;
  final int targetCount;
  final int createdCount;
  final UserSummary? sentBy;
  final DateTime? createdAt;

  bool get isRunning => status == 'pending' || status == 'processing';
}

/// A pollable read (`?ifChanged=`): [unchanged] when nothing moved since
/// [state]; [pollAfterMs] is null once the server says to stop.
class Polled<T> {
  Polled({required this.unchanged, this.data, this.state, this.pollAfterMs});
  final bool unchanged;
  final T? data;
  final String? state;
  final int? pollAfterMs;
}

class GroupStats {
  GroupStats({
    required this.isParent,
    required this.groupCount,
    required this.currentMembers,
    required this.activeMembers,
    required this.postCount,
    required this.commentCount,
    required this.members,
    required this.activity,
    required this.subGroups,
  });
  factory GroupStats.fromJson(Json j) => GroupStats(
    isParent: _bool(j['isParent']),
    groupCount: _int(j['groupCount']),
    currentMembers: _int(j['currentMembers']),
    activeMembers: _int(j['activeMembers']),
    postCount: _int(j['postCount']),
    commentCount: _int(j['commentCount']),
    members: [
      for (final p in _list(j['members'], (x) => x))
        (date: _str(p['date']) ?? '', members: _int(p['members'])),
    ],
    activity: [
      for (final p in _list(j['activity'], (x) => x))
        (
          date: _str(p['date']) ?? '',
          posts: _int(p['posts']),
          comments: _int(p['comments']),
        ),
    ],
    subGroups: [
      for (final s in _list(j['subGroups'], (x) => x))
        (
          group: GroupSummary.fromJson(_map(s['group'])),
          members: _int(s['members']),
          postCount: _int(s['postCount']),
        ),
    ],
  );
  final bool isParent;
  final int groupCount;
  final int currentMembers;
  final int activeMembers;
  final int postCount;
  final int commentCount;
  final List<({String date, int members})> members;
  final List<({String date, int posts, int comments})> activity;
  final List<({GroupSummary group, int members, int postCount})> subGroups;
}

class GroupChat {
  GroupChat({this.conversationId, this.messageCount, this.canCreate = false});
  factory GroupChat.fromJson(Json j) => GroupChat(
    conversationId: _intOrNull(j['conversationId']),
    messageCount: _intOrNull(j['messageCount']),
    canCreate: _bool(_map(j['can'])['create']),
  );
  final int? conversationId;
  final int? messageCount;
  final bool canCreate;
  bool get exists => conversationId != null;
}

class AudiencePreview {
  AudiencePreview({
    required this.removed,
    required this.removedCount,
    required this.descendantRemovedCount,
    required this.withdrawnInviteCount,
    required this.actorRemoved,
  });
  factory AudiencePreview.fromJson(Json j) => AudiencePreview(
    removed: [
      for (final r in _list(j['removed'], (x) => x))
        (
          user: UserSummary.fromJson(_map(r['user'])),
          status: _str(r['status']) ?? 'active',
        ),
    ],
    removedCount: _int(j['removedCount']),
    descendantRemovedCount: _int(j['descendantRemovedCount']),
    withdrawnInviteCount: _int(j['withdrawnInviteCount']),
    actorRemoved: _bool(j['actorRemoved']),
  );
  final List<({UserSummary user, String status})> removed;
  final int removedCount;
  final int descendantRemovedCount;
  final int withdrawnInviteCount;
  final bool actorRemoved;

  bool get isEmpty =>
      !actorRemoved &&
      removedCount == 0 &&
      descendantRemovedCount == 0 &&
      withdrawnInviteCount == 0;
}

class MovePreview {
  MovePreview({
    this.audience,
    required this.removedCount,
    this.actorRemoved = false,
  });
  factory MovePreview.fromJson(Json j) => MovePreview(
    audience: _str(j['audience']),
    removedCount: _int(j['removedCount']),
    actorRemoved: _bool(j['actorRemoved']),
  );
  final String? audience;
  final int removedCount;
  final bool actorRemoved;
}

class MessengerImportAuthor {
  MessengerImportAuthor({required this.id, required this.name, this.user});
  factory MessengerImportAuthor.fromJson(Json j) => MessengerImportAuthor(
    id: _int(j['id']),
    name: _str(j['name']) ?? '',
    user: _user(j['user']),
  );
  final int id;
  final String name;
  final UserSummary? user;
}

class MessengerImport {
  MessengerImport({
    required this.id,
    required this.status,
    required this.title,
    required this.messageCount,
    this.importedCount,
    this.error,
    this.authors = const [],
    this.committedAt,
    this.can = const {},
  });
  factory MessengerImport.fromJson(Json j) => MessengerImport(
    id: _int(j['id']),
    status: _str(j['status']) ?? 'draft',
    title: _str(j['title']) ?? '',
    messageCount: _int(j['messageCount']),
    importedCount: _intOrNull(j['importedCount']),
    error: _str(j['error']),
    authors: _list(j['authors'], MessengerImportAuthor.fromJson),
    committedAt: _date(j['committedAt']),
    can: _can(j['can']),
  );
  final int id;
  final String status;
  final String title;
  final int messageCount;
  final int? importedCount;
  final String? error;
  final List<MessengerImportAuthor> authors;
  final DateTime? committedAt;
  final Map<String, bool> can;
}
