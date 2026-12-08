// The messages area's models: what `Conversation` and `Message` in
// lib/core/api/models.dart do not parse (read from their `raw`), and the
// shapes only this area uses. Parsed defensively, as the core models are.

import 'package:priota/core/api/models.dart';

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

int? _intOrNull(Object? v) => v is num ? v.toInt() : null;

String? _str(Object? v) => v is String ? v : null;

Json _map(Object? v) => v is Json ? v : const {};

List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.whereType<Json>().map(parse).toList() : <T>[];

/// Route data from the successful request that sent the first message.
class ConversationAfterSend {
  const ConversationAfterSend(this.conversation, this.body);

  final Conversation conversation;
  final String body;
}

/// One seat in a conversation (`ConversationParticipant`).
class Participant {
  Participant({required this.user, required this.isSelf});

  factory Participant.fromJson(Json j) => Participant(
    user: UserSummary.fromJson(_map(j['user'])),
    isSelf: j['isSelf'] == true,
  );

  final UserSummary user;
  final bool isSelf;
}

/// A group both (or all) share, with when each joined (`TenuredGroup`).
class TenuredGroup {
  TenuredGroup({required this.group, required this.members});

  factory TenuredGroup.fromJson(Json j) => TenuredGroup(
    group: GroupSummary.fromJson(_map(j['group'])),
    members: _list(
      j['members'],
      (m) => TenuredMember(
        user: UserSummary.fromJson(_map(m['user'])),
        joinedAt: _date(m['joinedAt']),
      ),
    ),
  );

  final GroupSummary group;
  final List<TenuredMember> members;
}

class TenuredMember {
  TenuredMember({required this.user, this.joinedAt});

  final UserSummary user;
  final DateTime? joinedAt;
}

/// A request from someone who shares no group (`ConversationSenderContext`).
class SenderContext {
  SenderContext({
    required this.mitIdVerified,
    required this.thetaVerified,
    this.memberSince,
    this.eventId,
    this.eventTitle,
    this.eventRelation,
  });

  static SenderContext? maybe(Object? v) {
    if (v is! Json) return null;
    final e = v['event'];
    return SenderContext(
      mitIdVerified: v['mitIdVerified'] == true,
      thetaVerified: v['thetaVerified'] == true,
      memberSince: _date(v['memberSince']),
      eventId: e is Json ? _intOrNull(e['id']) : null,
      eventTitle: e is Json ? _str(e['title']) : null,
      eventRelation: e is Json ? _str(e['relation']) : null,
    );
  }

  final bool mitIdVerified;
  final bool thetaVerified;
  final DateTime? memberSince;
  final int? eventId;
  final String? eventTitle;

  /// `organizer` or `requester`.
  final String? eventRelation;
}

/// What `Conversation` (core) leaves in `raw`.
extension ConversationDetails on Conversation {
  /// The whole roster, the viewer's own seat (`isSelf`) included.
  List<Participant> get participants =>
      _list(raw['participants'], Participant.fromJson);

  List<Participant> get formerParticipants =>
      _list(raw['formerParticipants'], Participant.fromJson);

  int get participantCount =>
      _int(raw['participantCount'], participants.length);

  int get deletedParticipantCount => _int(raw['deletedParticipantCount']);

  UserSummary? get addedBy => UserSummary.maybe(raw['addedBy']);

  UserSummary? get createdBy => UserSummary.maybe(raw['createdBy']);

  UserSummary? get self {
    for (final p in participants) {
      if (p.isSelf) return p.user;
    }
    return null;
  }

  List<TenuredGroup> get sharedGroups =>
      _list(raw['sharedGroups'], TenuredGroup.fromJson);

  SenderContext? get senderContext => SenderContext.maybe(raw['senderContext']);

  bool get mutedFlag => raw['muted'] == true;

  DateTime? get mutedUntil => _date(raw['mutedUntil']);

  /// `isMuted` upstream: a timed mute that has ended is over, whatever the
  /// last read said.
  bool isMutedAt(DateTime now) =>
      mutedFlag && (mutedUntil == null || mutedUntil!.isAfter(now));

  bool get isMuted => isMutedAt(DateTime.now());

  /// Null: the switch does not apply here (OSO-1612).
  bool? get postCardPush =>
      raw['postCardPush'] is bool ? raw['postCardPush'] as bool : null;

  int? get lastReadMessageId => _intOrNull(raw['lastReadMessageId']);

  /// `user_left`, `user_rejoined`, `call_missed` or null.
  String? get lastActionCode => _str(_map(raw['lastMessage'])['actionCode']);

  bool get hasActiveCall => raw['activeCall'] is Json;

  bool canDo(String what) => can[what] == true;
}

/// What `Message` (core) leaves in `raw`.
extension MessageDetails on Message {
  String? get actionCode => _str(raw['actionCode']);

  MessageCall? get call => MessageCall.maybe(raw['call']);

  UserSummary? get sharedBy => UserSummary.maybe(raw['sharedBy']);

  /// Null while a video holds the message back.
  bool get isPublished =>
      !raw.containsKey('publishedAt') || raw['publishedAt'] != null;

  int? get replyToMessageId => _intOrNull(raw['replyToMessageId']);

  String? get bodyHtml => _str(raw['bodyHtml']);

  /// The quoted message's author and kind (`MessageQuote`); null when the
  /// quoted one is gone.
  Json? get replyToRaw =>
      raw['replyTo'] is Json ? raw['replyTo'] as Json : null;

  UserSummary? get replyToAuthor => UserSummary.maybe(replyToRaw?['author']);

  String? get replyToImportedAuthorName =>
      _str(replyToRaw?['importedAuthorName']);

  String? get replyToAttachmentKind => _str(replyToRaw?['attachmentKind']);

  bool canDo(String what) => can[what] == true;

  /// Plain words of the message, for a quote, a copy or a request preview.
  String get plainText {
    final md = bodyMarkdown?.trim() ?? '';
    if (md.isNotEmpty) return md;
    final html = bodyHtml ?? '';
    return html
        .replaceAll(RegExp(r'<br\s*/?>'), '\n')
        .replaceAll(RegExp(r'</p>\s*<p>'), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }

  /// The same message with other reactions (the PUT/DELETE answer).
  Message withReactions(List<Json> reactions) =>
      Message.fromJson({...raw, 'reactions': reactions});

  /// The same message with new words (an edit's answer is the whole
  /// message, so this is only for tests and optimistic use).
  Message withRaw(Json patch) => Message.fromJson({...raw, ...patch});
}

/// A call in the history (`MessageCall`). Priota shows the line only.
class MessageCall {
  MessageCall({
    required this.kind,
    required this.media,
    required this.state,
    this.endReason,
    this.createdBy,
    required this.participantCount,
    required this.joined,
  });

  static MessageCall? maybe(Object? v) {
    if (v is! Json) return null;
    return MessageCall(
      kind: _str(v['kind']) ?? 'direct',
      media: _str(v['media']) ?? 'audio',
      state: _str(v['state']) ?? 'ended',
      endReason: _str(v['endReason']),
      createdBy: _intOrNull(v['createdBy']),
      participantCount: _int(v['participantCount']),
      joined: v['joined'] == true,
    );
  }

  final String kind;
  final String media;
  final String state;
  final String? endReason;
  final int? createdBy;
  final int participantCount;
  final bool joined;
}

/// A hit in `GET /conversations/search`.
class MessageSearchHit {
  MessageSearchHit({
    required this.messageId,
    required this.conversation,
    required this.createdAt,
    this.author,
    this.importedAuthorName,
    required this.isMine,
    required this.excerpt,
    required this.matchStart,
    required this.matchLength,
  });

  factory MessageSearchHit.fromJson(Json j) => MessageSearchHit(
    messageId: _int(j['messageId']),
    conversation: Conversation.fromJson(_map(j['conversation'])),
    createdAt: _date(j['createdAt']) ?? DateTime.now(),
    author: UserSummary.maybe(j['author']),
    importedAuthorName: _str(j['importedAuthorName']),
    isMine: j['isMine'] == true,
    excerpt: _str(j['excerpt']) ?? '',
    matchStart: _int(j['matchStart']),
    matchLength: _int(j['matchLength']),
  );

  final int messageId;
  final Conversation conversation;
  final DateTime createdAt;
  final UserSummary? author;
  final String? importedAuthorName;
  final bool isMine;
  final String excerpt;
  final int matchStart;
  final int matchLength;
}

/// A person from `GET /users` (`UserSearchResult`).
class UserSearchResult {
  UserSearchResult({
    required this.user,
    this.sharedGroupNames = const [],
    this.sharedGroupTotal = 0,
  });

  factory UserSearchResult.fromJson(Json j) {
    final shared = j['sharedGroups'];
    return UserSearchResult(
      user: UserSummary.fromJson(j),
      sharedGroupNames: shared is Json
          ? _list(
              shared['groups'],
              GroupSummary.fromJson,
            ).map((g) => g.name).toList()
          : const [],
      sharedGroupTotal: shared is Json ? _int(shared['total']) : 0,
    );
  }

  final UserSummary user;
  final List<String> sharedGroupNames;
  final int sharedGroupTotal;
}

/// `GET /users/{id}/messaging`: may I write, and is there a thread already.
class UserMessaging {
  UserMessaging({
    required this.canMessage,
    this.reason,
    this.conversationId,
    this.isRequest,
    this.leftConversationId,
    required this.firstMessageIsRequest,
    required this.recipientReadOnly,
  });

  factory UserMessaging.fromJson(Json j) => UserMessaging(
    canMessage: j['canMessage'] == true,
    reason: _str(j['reason']),
    conversationId: _intOrNull(j['conversationId']),
    isRequest: j['isRequest'] is bool ? j['isRequest'] as bool : null,
    leftConversationId: _intOrNull(j['leftConversationId']),
    firstMessageIsRequest: j['firstMessageIsRequest'] == true,
    recipientReadOnly: j['recipientReadOnly'] == true,
  );

  final bool canMessage;

  /// `no_shared_group` or `recipient_setting`.
  final String? reason;
  final int? conversationId;
  final bool? isRequest;
  final int? leftConversationId;
  final bool firstMessageIsRequest;
  final bool recipientReadOnly;
}

/// `GET /conversations/with`.
class ConversationsWith {
  ConversationsWith({this.conversationId, this.leftConversationId});

  factory ConversationsWith.fromJson(Json j) => ConversationsWith(
    conversationId: _intOrNull(j['conversationId']),
    leftConversationId: _intOrNull(j['leftConversationId']),
  );

  final int? conversationId;
  final int? leftConversationId;
}

/// `GET /conversations/{id}/report-targets`.
class ReportTargets {
  ReportTargets({
    required this.user,
    required this.groups,
    required this.toStaff,
    required this.alreadyReported,
    required this.alreadyReportedIllegal,
    required this.canReport,
    required this.canReportIllegal,
  });

  factory ReportTargets.fromJson(Json j) {
    final can = _map(j['can']);
    return ReportTargets(
      user: UserSummary.fromJson(_map(j['user'])),
      groups: _list(j['groups'], GroupSummary.fromJson),
      toStaff: j['toStaff'] == true,
      alreadyReported: j['alreadyReported'] == true,
      alreadyReportedIllegal: j['alreadyReportedIllegal'] == true,
      canReport: can['report'] == true,
      canReportIllegal: can['reportIllegal'] == true,
    );
  }

  final UserSummary user;
  final List<GroupSummary> groups;
  final bool toStaff;
  final bool alreadyReported;
  final bool alreadyReportedIllegal;
  final bool canReport;
  final bool canReportIllegal;
}

/// `POST /conversations/{id}/reports`.
class DmReportResult {
  DmReportResult({required this.blocked, required this.declined});

  factory DmReportResult.fromJson(Json j) => DmReportResult(
    blocked: j['blocked'] == true,
    declined: j['declined'] == true,
  );

  final bool blocked;
  final bool declined;
}

/// A conversation's invite link and its URL (two calls upstream).
class ShownInviteLink {
  ShownInviteLink({required this.url, required this.joinCount});

  final String url;
  final int joinCount;
}

/// `GET /groups/{ref}/chat`.
class GroupChat {
  GroupChat({this.conversationId, this.messageCount, required this.canCreate});

  factory GroupChat.fromJson(Json j) => GroupChat(
    conversationId: _intOrNull(j['conversationId']),
    messageCount: _intOrNull(j['messageCount']),
    canCreate: _map(j['can'])['create'] == true,
  );

  final int? conversationId;
  final int? messageCount;
  final bool canCreate;
}

/// One row of `GET /me/blocks`.
class BlockedUser {
  BlockedUser({required this.user, this.createdAt});

  factory BlockedUser.fromJson(Json j) => BlockedUser(
    user: UserSummary.fromJson(_map(j['user'])),
    createdAt: _date(j['createdAt']),
  );

  final UserSummary user;
  final DateTime? createdAt;
}

/// Who reacted with what (`Reactor`).
class Reactor {
  Reactor({required this.user, required this.emoji, this.url});

  factory Reactor.fromJson(Json j) => Reactor(
    user: UserSummary.fromJson(_map(j['user'])),
    emoji: _str(j['emoji']) ?? '',
    url: _str(j['url']),
  );

  final UserSummary user;
  final String emoji;
  final String? url;
}

/// Who a post's "Skriv til deltagerne" goes to (`GET /posts/{id}/participants`).
class PostParticipants {
  PostParticipants({
    required this.users,
    required this.total,
    this.conversationId,
  });

  factory PostParticipants.fromJson(Json j) => PostParticipants(
    users: _list(j['users'], UserSummary.fromJson),
    total: _int(j['total']),
    conversationId: _intOrNull(j['conversationId']),
  );

  final List<UserSummary> users;
  final int total;
  final int? conversationId;
}

/// A file picked for a message, uploaded or on its way.
class PendingAttachment {
  PendingAttachment({required this.key, required this.filename});

  final String key;
  final String filename;
  int? uploadId;
  String? kind;
  String? error;

  bool get ready => uploadId != null;
}
