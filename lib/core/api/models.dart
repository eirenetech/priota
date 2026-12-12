// Hand-written models for the parts of Theta's API this client uses. The
// source of truth is backend/openapi.json in osogdata/theta; every field here
// is parsed defensively so an additive API change never breaks a screen.

import 'package:priota/l10n/app/core.dart';
import 'package:priota/l10n/l10n.dart';
import 'package:priota/l10n/theta/c_comments.dart';
import 'package:priota/l10n/theta/c_group_header.dart';
import 'package:priota/l10n/theta/c_reactions.dart';
import 'package:priota/l10n/theta/dms.dart';

typedef Json = Map<String, dynamic>;

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

bool _bool(Object? v) => v == true;

String? _str(Object? v) => v is String ? v : null;

Json _map(Object? v) => v is Json ? v : const {};

List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.whereType<Json>().map(parse).toList() : <T>[];

Map<String, bool> _can(Object? v) => {
  if (v is Json)
    for (final e in v.entries)
      if (e.value is bool) e.key: e.value as bool,
};

List<Json>? _blocks(Object? v) =>
    v is List ? v.whereType<Json>().toList() : null;

class Avatar {
  Avatar({this.small, this.medium, this.large});

  factory Avatar.fromJson(Object? v) {
    final j = _map(v);
    return Avatar(
      small: _str(j['small']),
      medium: _str(j['medium']),
      large: _str(j['large']),
    );
  }

  final String? small;
  final String? medium;
  final String? large;
}

class UserSummary {
  UserSummary({
    required this.id,
    this.name,
    required this.avatar,
    this.isBot = false,
  });

  factory UserSummary.fromJson(Json j) => UserSummary(
    id: _int(j['id']),
    name: _str(j['name']),
    avatar: Avatar.fromJson(j['avatar']),
    isBot: _bool(j['isBot']),
  );

  static UserSummary? maybe(Object? v) =>
      v is Json ? UserSummary.fromJson(v) : null;

  final int id;
  final String? name;
  final Avatar avatar;
  final bool isBot;

  String get displayName =>
      name ?? DmsMessages.forLocale(activeLocale).deletedPerson;
}

class GroupSummary {
  GroupSummary({required this.id, required this.slug, required this.name});

  factory GroupSummary.fromJson(Json j) => GroupSummary(
    id: _int(j['id']),
    slug: _str(j['slug']) ?? '${j['id']}',
    name: _str(j['name']) ?? '',
  );

  static GroupSummary? maybe(Object? v) =>
      v is Json ? GroupSummary.fromJson(v) : null;

  final int id;
  final String slug;
  final String name;
}

class Badges {
  Badges({
    this.unreadNotificationCount = 0,
    this.unreadConversationCount = 0,
    this.hasUnseenDmActivity = false,
  });

  factory Badges.fromJson(Object? v) {
    final j = _map(v);
    return Badges(
      unreadNotificationCount: _int(j['unreadNotificationCount']),
      unreadConversationCount: _int(j['unreadConversationCount']),
      hasUnseenDmActivity: _bool(j['hasUnseenDmActivity']),
    );
  }

  final int unreadNotificationCount;
  final int unreadConversationCount;
  final bool hasUnseenDmActivity;
}

class Me {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  Me({
    this.raw = const {},
    this.can = const {},
    required this.id,
    this.name,
    required this.email,
    required this.avatar,
    required this.badges,
    this.locale,
    this.theme,
    this.textSize,
    this.boldText = false,
    this.highContrast = false,
  });

  factory Me.fromJson(Json j) => Me(
    raw: j,
    can: _can(j['can']),
    id: _int(j['id']),
    name: _str(j['name']),
    email: _str(j['email']) ?? '',
    avatar: Avatar.fromJson(j['avatar']),
    badges: Badges.fromJson(j['badges']),
    locale: _str(j['locale']),
    theme: _str(j['theme']),
    textSize: _str(j['textSize']),
    boldText: j['boldText'] == true,
    highContrast: j['highContrast'] == true,
  );

  /// `da`, `en`, `kl` or null (never chosen: Danish).
  final String? locale;
  final String? theme;
  final String? textSize;
  final bool boldText;
  final bool highContrast;

  final int id;
  final String? name;
  final String email;
  final Avatar avatar;
  final Badges badges;
}

class Reaction {
  Reaction({
    required this.emoji,
    required this.count,
    this.url,
    this.mine = false,
  });

  factory Reaction.fromJson(Json j) => Reaction(
    emoji: _str(j['emoji']) ?? '',
    count: _int(j['count']),
    url: _str(j['url']),
    mine: _bool(j['mine']),
  );

  final String emoji;
  final int count;
  final String? url;
  final bool mine;
}

/// `ReactionSummary` on posts and comments; message reactions are a bare list
/// of the same items, so [ReactionSummary.fromList] covers those.
class ReactionSummary {
  ReactionSummary(this.counts);

  factory ReactionSummary.fromJson(Object? v) =>
      ReactionSummary(_list(_map(v)['counts'], Reaction.fromJson));

  factory ReactionSummary.fromList(Object? v) =>
      ReactionSummary(_list(v, Reaction.fromJson));

  final List<Reaction> counts;
}

class Attachment {
  Attachment({
    required this.id,
    required this.kind,
    required this.status,
    this.url,
    this.thumb,
    this.display,
    this.posterUrl,
    this.hlsUrl,
    required this.filename,
    this.width,
    this.height,
    this.altText,
  });

  factory Attachment.fromJson(Json j) {
    final r = _map(j['renditions']);
    return Attachment(
      id: _int(j['id']),
      kind: _str(j['kind']) ?? 'file',
      status: _str(j['status']) ?? 'ready',
      url: _str(j['url']),
      thumb: _str(r['grid']) ?? _str(r['thumb']),
      display: _str(r['display']),
      posterUrl: _str(j['posterUrl']),
      hlsUrl: _str(j['hlsUrl']),
      filename: _str(j['filename']) ?? 'fil',
      width: j['width'] is num ? _int(j['width']) : null,
      height: j['height'] is num ? _int(j['height']) : null,
      altText: _str(j['altText']),
    );
  }

  final int id;
  final String kind;
  final String status;
  final String? url;
  final String? thumb;
  final String? display;
  final String? posterUrl;
  final String? hlsUrl;
  final String filename;
  final int? width;
  final int? height;
  final String? altText;

  bool get isImage => kind == 'image';
  String? get bestImage => display ?? url ?? thumb;
}

class PollOption {
  PollOption({required this.html, this.voteCount});

  factory PollOption.fromJson(Json j) => PollOption(
    html: _str(j['html']) ?? '',
    voteCount: j['voteCount'] is num ? _int(j['voteCount']) : null,
  );

  final String html;
  final int? voteCount;
}

class Poll {
  Poll({required this.name, required this.options, this.voterCount});

  factory Poll.fromJson(Json j) => Poll(
    name: _str(j['name']) ?? '',
    options: _list(j['options'], PollOption.fromJson),
    voterCount: j['voterCount'] is num ? _int(j['voterCount']) : null,
  );

  final String name;
  final List<PollOption> options;
  final int? voterCount;
}

class FeedEvent {
  FeedEvent({required this.title, this.startsAt, this.location});

  static FeedEvent? maybe(Object? v) {
    if (v is! Json) return null;
    return FeedEvent(
      title: _str(v['title']) ?? '',
      startsAt: _date(v['startsAt']),
      location: _str(v['location']),
    );
  }

  final String title;
  final DateTime? startsAt;
  final String? location;
}

/// A post as the feed, group pages and `GET /posts/{id}` return it
/// (`PostCard`; `Post` is the same without `comments`).
class PostCard {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  PostCard({
    this.raw = const {},
    this.can = const {},
    required this.id,
    required this.group,
    this.author,
    this.isAnonymous = false,
    this.title,
    this.bodyBlocks,
    required this.excerpt,
    required this.attachments,
    required this.polls,
    this.event,
    required this.createdAt,
    this.editedAt,
    required this.replyCount,
    required this.reactions,
    required this.comments,
    this.isPinned = false,
    this.unreadCommentCount = 0,
    this.canComment = false,
    this.canReact = false,
    this.permalink,
  });

  factory PostCard.fromJson(Json j) {
    final can = _map(j['can']);
    return PostCard(
      raw: j,
      can: _can(j['can']),
      id: _int(j['id']),
      group: GroupSummary.fromJson(_map(j['group'])),
      author: UserSummary.maybe(j['author']),
      isAnonymous: _bool(j['isAnonymous']),
      title: _str(j['title']),
      bodyBlocks: _blocks(j['bodyBlocks']),
      excerpt: _str(j['excerpt']) ?? '',
      attachments: _list(j['attachments'], Attachment.fromJson),
      polls: _list(j['polls'], Poll.fromJson),
      event: FeedEvent.maybe(j['event']),
      createdAt:
          _date(j['publishedAt']) ?? _date(j['createdAt']) ?? DateTime.now(),
      editedAt: _date(j['editedAt']),
      replyCount: _int(j['replyCount']),
      reactions: ReactionSummary.fromJson(j['reactions']),
      comments: _list(j['comments'], Comment.fromJson),
      isPinned: _bool(j['isPinned']),
      unreadCommentCount: _int(j['unreadCommentCount']),
      canComment: _bool(can['comment']),
      canReact: _bool(can['react']),
      permalink: _str(j['permalink']),
    );
  }

  final int id;
  final GroupSummary group;
  final UserSummary? author;
  final bool isAnonymous;
  final String? title;
  final List<Json>? bodyBlocks;
  final String excerpt;
  final List<Attachment> attachments;
  final List<Poll> polls;
  final FeedEvent? event;
  final DateTime createdAt;
  final DateTime? editedAt;
  final int replyCount;
  final ReactionSummary reactions;
  final List<Comment> comments;
  final bool isPinned;
  final int unreadCommentCount;
  final bool canComment;
  final bool canReact;
  final String? permalink;

  String get authorName => isAnonymous
      ? CCommentsMessages.forLocale(activeLocale).anonymous
      : (author?.displayName ??
            CReactionsMessages.forLocale(activeLocale).unknownName);

  PostCard withReactions(ReactionSummary r) => PostCard(
    raw: raw,
    can: can,
    id: id,
    group: group,
    author: author,
    isAnonymous: isAnonymous,
    title: title,
    bodyBlocks: bodyBlocks,
    excerpt: excerpt,
    attachments: attachments,
    polls: polls,
    event: event,
    createdAt: createdAt,
    editedAt: editedAt,
    replyCount: replyCount,
    reactions: r,
    comments: comments,
    isPinned: isPinned,
    unreadCommentCount: unreadCommentCount,
    canComment: canComment,
    canReact: canReact,
    permalink: permalink,
  );
}

class Comment {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  Comment({
    this.raw = const {},
    this.can = const {},
    required this.id,
    this.parentId,
    this.author,
    this.isAnonymous = false,
    this.bodyBlocks,
    required this.bodyHtml,
    required this.attachments,
    required this.createdAt,
    this.editedAt,
    required this.reactions,
    this.replyCount = 0,
    this.isHidden = false,
    this.isRemoved = false,
    this.depth = 0,
    this.canReply = false,
    this.canReact = false,
  });

  factory Comment.fromJson(Json j) {
    final can = _map(j['can']);
    return Comment(
      raw: j,
      can: _can(j['can']),
      id: _int(j['id']),
      parentId: j['parentId'] is num ? _int(j['parentId']) : null,
      author: UserSummary.maybe(j['author']),
      isAnonymous: _bool(j['isAnonymous']),
      bodyBlocks: _blocks(j['bodyBlocks']),
      bodyHtml: _str(j['bodyHtml']) ?? '',
      attachments: _list(j['attachments'], Attachment.fromJson),
      createdAt:
          _date(j['publishedAt']) ?? _date(j['createdAt']) ?? DateTime.now(),
      editedAt: _date(j['editedAt']),
      reactions: ReactionSummary.fromJson(j['reactions']),
      replyCount: _int(j['replyCount']),
      isHidden: _bool(j['isHidden']),
      isRemoved: j['state'] == 'removed',
      depth: _int(j['depth']),
      canReply: _bool(can['reply']),
      canReact: _bool(can['react']),
    );
  }

  final int id;
  final int? parentId;
  final UserSummary? author;
  final bool isAnonymous;
  final List<Json>? bodyBlocks;
  final String bodyHtml;
  final List<Attachment> attachments;
  final DateTime createdAt;
  final DateTime? editedAt;
  final ReactionSummary reactions;
  final int replyCount;
  final bool isHidden;
  final bool isRemoved;
  final int depth;
  final bool canReply;
  final bool canReact;

  String get authorName => isAnonymous
      ? CCommentsMessages.forLocale(activeLocale).anonymous
      : (author?.displayName ??
            CReactionsMessages.forLocale(activeLocale).unknownName);
}

class Group {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  Group({
    this.raw = const {},
    this.can = const {},
    required this.id,
    required this.slug,
    required this.name,
    this.description,
    this.descriptionBlocks,
    required this.privacyLevel,
    required this.memberCount,
    this.coverImageUrl,
    this.coverSquareUrl,
    this.unreadCount = 0,
    this.membershipStatus,
    this.membershipRole,
    this.requiresApproval = false,
    this.canReadContent = false,
    this.canJoin = false,
    this.canLeave = false,
    this.canWithdraw = false,
  });

  factory Group.fromJson(Json j) {
    final can = _map(j['can']);
    final vm = j['viewerMembership'];
    return Group(
      raw: j,
      can: _can(j['can']),
      id: _int(j['id']),
      slug: _str(j['slug']) ?? '${j['id']}',
      name: _str(j['name']) ?? '',
      description: _str(j['description']),
      descriptionBlocks: _blocks(j['descriptionBlocks']),
      privacyLevel: _str(j['privacyLevel']) ?? 'public_group',
      memberCount: _int(j['memberCount']),
      coverImageUrl: _str(j['coverImageUrl']),
      coverSquareUrl: _str(j['coverSquareUrl2x']) ?? _str(j['coverSquareUrl']),
      unreadCount: _int(j['unreadCount']),
      membershipStatus: vm is Json ? _str(vm['status']) : null,
      membershipRole: vm is Json ? _str(vm['role']) : null,
      requiresApproval: _bool(j['requiresApproval']),
      canReadContent: _bool(can['readContent']),
      canJoin: _bool(can['join']),
      canLeave: _bool(can['leave']),
      canWithdraw: _bool(can['withdraw']),
    );
  }

  final int id;
  final String slug;
  final String name;
  final String? description;
  final List<Json>? descriptionBlocks;
  final String privacyLevel;
  final int memberCount;
  final String? coverImageUrl;
  final String? coverSquareUrl;
  final int unreadCount;
  final String? membershipStatus;
  final String? membershipRole;
  final bool requiresApproval;
  final bool canReadContent;
  final bool canJoin;
  final bool canLeave;
  final bool canWithdraw;

  /// "Offentlig", "Privat", "Skjult" (Theta's group header words).
  String get privacyLabel =>
      CGroupHeaderMessages.forLocale(activeLocale).privacy(privacyLevel) ??
      privacyLevel;
}

class ConversationLastMessage {
  ConversationLastMessage({
    required this.excerpt,
    this.author,
    this.isMine = false,
    this.attachmentKind,
  });

  static ConversationLastMessage? maybe(Object? v) {
    if (v is! Json) return null;
    return ConversationLastMessage(
      excerpt: _str(v['excerpt']) ?? '',
      author: UserSummary.maybe(v['author']),
      isMine: _bool(v['isMine']),
      attachmentKind: _str(v['attachmentKind']),
    );
  }

  final String excerpt;
  final UserSummary? author;
  final bool isMine;
  final String? attachmentKind;
}

class Conversation {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  Conversation({
    this.raw = const {},
    this.can = const {},
    required this.id,
    this.name,
    required this.avatar,
    this.isGroup = false,
    this.isSelfConversation = false,
    this.group,
    required this.others,
    this.lastMessageAt,
    this.lastMessage,
    required this.state,
    this.isRequest = false,
    this.unreadCount = 0,
    this.hasUnseenActivity = false,
  });

  factory Conversation.fromJson(Json j) {
    final participants = j['participants'];
    final others = <UserSummary>[
      if (participants is List)
        for (final p in participants.whereType<Json>())
          if (p['isSelf'] != true && p['user'] is Json)
            UserSummary.fromJson(p['user'] as Json),
    ];
    return Conversation(
      raw: j,
      can: _can(j['can']),
      id: _int(j['id']),
      name: _str(j['name']),
      avatar: Avatar.fromJson(j['avatar']),
      isGroup: _bool(j['isGroup']),
      isSelfConversation: _bool(j['isSelfConversation']),
      group: GroupSummary.maybe(j['group']),
      others: others,
      lastMessageAt: _date(j['lastMessageAt']),
      lastMessage: ConversationLastMessage.maybe(j['lastMessage']),
      state: _str(j['state']) ?? 'accepted',
      isRequest: _bool(j['isRequest']),
      unreadCount: _int(j['unreadCount']),
      hasUnseenActivity: _bool(j['hasUnseenActivity']),
    );
  }

  final int id;
  final String? name;
  final Avatar avatar;
  final bool isGroup;
  final bool isSelfConversation;
  final GroupSummary? group;
  final List<UserSummary> others;
  final DateTime? lastMessageAt;
  final ConversationLastMessage? lastMessage;
  final String state;
  final bool isRequest;
  final int unreadCount;
  final bool hasUnseenActivity;

  String get title {
    if (name != null && name!.isNotEmpty) return name!;
    if (group != null) return group!.name;
    if (isSelfConversation) return CoreAppMessages.active.notesToSelf;
    if (others.isEmpty) {
      return DmsMessages.forLocale(activeLocale).conversationTitle;
    }
    return others.map((u) => u.displayName).join(', ');
  }

  bool get isUnread => unreadCount > 0 || hasUnseenActivity;
}

class MessageQuote {
  MessageQuote({this.authorName, required this.excerpt});

  static MessageQuote? maybe(Object? v) {
    if (v is! Json) return null;
    return MessageQuote(
      authorName:
          UserSummary.maybe(v['author'])?.displayName ??
          _str(v['importedAuthorName']),
      excerpt: _str(v['excerpt']) ?? '',
    );
  }

  final String? authorName;
  final String excerpt;
}

class Message {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  Message({
    this.raw = const {},
    this.can = const {},
    required this.id,
    required this.kind,
    this.post,
    this.actionText,
    this.author,
    this.importedAuthorName,
    this.bodyBlocks,
    this.bodyMarkdown,
    required this.createdAt,
    this.editedAt,
    this.replyTo,
    required this.reactions,
    required this.attachments,
    this.isMine = false,
  });

  factory Message.fromJson(Json j) => Message(
    raw: j,
    can: _can(j['can']),
    id: _int(j['id']),
    kind: _str(j['kind']) ?? 'regular',
    post: j['post'] is Json ? PostCard.fromJson(j['post'] as Json) : null,
    actionText: _str(j['actionText']),
    author: UserSummary.maybe(j['author']),
    importedAuthorName: _str(j['importedAuthorName']),
    bodyBlocks: _blocks(j['bodyBlocks']),
    bodyMarkdown: _str(j['bodyMarkdown']),
    createdAt:
        _date(j['publishedAt']) ?? _date(j['createdAt']) ?? DateTime.now(),
    editedAt: _date(j['editedAt']),
    replyTo: MessageQuote.maybe(j['replyTo']),
    reactions: ReactionSummary.fromList(j['reactions']),
    attachments: _list(j['attachments'], Attachment.fromJson),
    isMine: _bool(j['isMine']),
  );

  final int id;
  final String kind;
  final PostCard? post;
  final String? actionText;
  final UserSummary? author;
  final String? importedAuthorName;
  final List<Json>? bodyBlocks;
  final String? bodyMarkdown;
  final DateTime createdAt;
  final DateTime? editedAt;
  final MessageQuote? replyTo;
  final ReactionSummary reactions;
  final List<Attachment> attachments;
  final bool isMine;

  String get authorName =>
      author?.displayName ??
      importedAuthorName ??
      CReactionsMessages.forLocale(activeLocale).unknownName;
}

class AppNotification {
  /// The whole JSON object, for fields this model does not parse yet. Read
  /// it in a feature rather than adding to this shared file.
  final Json raw;

  /// The viewer's capabilities (`can` in the API), e.g. `can['pin']`.
  final Map<String, bool> can;

  AppNotification({
    this.raw = const {},
    this.can = const {},
    required this.id,
    required this.type,
    required this.isRead,
    required this.createdAt,
    required this.text,
    required this.href,
    this.actor,
    this.excerpt,
    this.group,
    this.postId,
    required this.groupedIds,
  });

  factory AppNotification.fromJson(Json j) {
    final id = _int(j['id']);
    final grouped = j['groupedIds'];
    return AppNotification(
      raw: j,
      can: _can(j['can']),
      id: id,
      type: _str(j['notificationType']) ?? '',
      isRead: _bool(j['isRead']),
      createdAt: _date(j['createdAt']) ?? DateTime.now(),
      text: _str(j['text']) ?? '',
      href: _str(j['href']) ?? '',
      actor: UserSummary.maybe(j['actor']),
      excerpt: _str(j['excerpt']),
      group: GroupSummary.maybe(j['group']),
      postId: j['postId'] is num ? _int(j['postId']) : null,
      groupedIds: grouped is List && grouped.isNotEmpty
          ? grouped.whereType<num>().map((n) => n.toInt()).toList()
          : [id],
    );
  }

  final int id;
  final String type;
  final bool isRead;
  final DateTime createdAt;
  final String text;
  final String href;
  final UserSummary? actor;
  final String? excerpt;
  final GroupSummary? group;
  final int? postId;
  final List<int> groupedIds;
}
