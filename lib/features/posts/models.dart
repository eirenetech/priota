// Models for the posts area: the parts of `Post`, `Comment` and friends the
// core models do not parse (read from `raw`), and the area's own schemas
// (polls with votes, app cards, reactors, rules, link previews, upload
// limits, video tickets). Parsed defensively, as lib/core/api/models.dart.

import 'package:priota/core/api/models.dart';
import 'package:priota/core/api/upload.dart';

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

int _int(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

int? _intOrNull(Object? v) => v is num ? v.toInt() : null;

String? _str(Object? v) => v is String ? v : null;

Json _map(Object? v) => v is Json ? v : const {};

List<T> _list<T>(Object? v, T Function(Json) parse) =>
    v is List ? v.whereType<Json>().map(parse).toList() : <T>[];

Map<String, bool> _can(Object? v) => {
  if (v is Json)
    for (final e in v.entries)
      if (e.value is bool) e.key: e.value as bool,
};

/// Marks a post the viewer just deleted: [showPostActions] returns such a
/// copy so the caller can drop it from its list.
const _removedKey = '__priotaRemoved';

/// An attachment with every field the API sends (`Attachment` in the spec);
/// the core model leaves out `uploadId`, `hlsUrl`, `waveform`, ….
class PostAttachment {
  PostAttachment(this.raw);

  final Json raw;

  int get id => _int(raw['id']);
  int get uploadId => _int(raw['uploadId'], id);
  String get kind => _str(raw['kind']) ?? 'file';
  String get status => _str(raw['status']) ?? 'ready';
  String? get url => _str(raw['url']);
  String? get hlsUrl => _str(raw['hlsUrl']);
  String? get posterUrl => _str(raw['posterUrl']);
  String get filename => _str(raw['filename']) ?? '';
  String? get contentType => _str(raw['contentType']);
  int get filesize => _int(raw['filesize']);
  int? get width => _intOrNull(raw['width']);
  int? get height => _intOrNull(raw['height']);
  int? get durationSeconds => _intOrNull(raw['durationSeconds']);
  bool get unplayable => raw['unplayable'] == true;
  String? get altText => _str(raw['altText']);
  bool get inDocuments => raw['inDocuments'] == true;

  String? get thumb {
    final r = _map(raw['renditions']);
    return _str(r['grid']) ?? _str(r['thumb']);
  }

  String? get display => _str(_map(raw['renditions'])['display']) ?? url;

  bool get isReady => status == 'ready';
  bool get isImage => kind == 'image';
  bool get isVideo => kind == 'video';
  bool get isAudio => kind == 'audio';
  bool get isMedia => isImage || isVideo;
}

List<PostAttachment> attachmentsOf(Json raw) =>
    _list(raw['attachments'], PostAttachment.new);

/// The fields of `Post`/`PostCard` this area needs beyond the core model.
extension PostCardX on PostCard {
  String? get bodyHtml => _str(raw['bodyHtml']);

  /// Only present when the viewer may edit (`GET /posts/{id}`).
  String? get bodyMarkdown => _str(raw['bodyMarkdown']);
  bool get isPublic => raw['isPublic'] == true;
  bool get isHidden => raw['isHidden'] == true;
  bool get notificationsMuted => raw['notificationsMuted'] == true;

  /// Null while the post waits for a video to finish (author only).
  DateTime? get publishedAt => _date(raw['publishedAt']);
  bool get isPending => raw.containsKey('publishedAt') && publishedAt == null;
  DateTime get created => _date(raw['createdAt']) ?? createdAt;
  String? get dismissedLinkPreviewUrl => _str(raw['dismissedLinkPreviewUrl']);
  int get topLevelCommentCount => _int(raw['topLevelCommentCount'], replyCount);
  List<PostAttachment> get allAttachments => attachmentsOf(raw);
  List<PollData> get fullPolls => _list(raw['polls'], PollData.fromJson);
  AppCardData? get appCard =>
      raw['appCard'] is Json ? AppCardData.fromJson(raw['appCard']) : null;
  ViaApp? get viaApp => ViaApp.maybe(raw['viaApp']);
  GroupSummary? get broadcastParent =>
      GroupSummary.maybe(_map(raw['broadcast'])['parent']);
  bool get wasRemoved => raw[_removedKey] == true;

  /// The post as the server describes it, with fields replaced.
  PostCard copyWithRaw(Json patch) => PostCard.fromJson({...raw, ...patch});

  /// A copy marked as deleted, for callers of [showPostActions].
  PostCard markedRemoved() => copyWithRaw({_removedKey: true});

  String get path => '/grupper/${group.slug}/opslag/$id';
}

extension CommentX on Comment {
  bool get isPending =>
      raw.containsKey('publishedAt') && raw['publishedAt'] == null;
  bool get isOptimistic => id < 0;
  List<PostAttachment> get allAttachments => attachmentsOf(raw);
  bool get byAnonymousPostAuthor => raw['byAnonymousPostAuthor'] == true;
  ViaApp? get viaApp => ViaApp.maybe(raw['viaApp']);
  String? get dismissedLinkPreviewUrl => _str(raw['dismissedLinkPreviewUrl']);
}

class ViaApp {
  ViaApp({required this.name, this.logoUrl, this.postedAsApp = false});

  static ViaApp? maybe(Object? v) {
    if (v is! Json) return null;
    return ViaApp(
      name: _str(v['name']) ?? '',
      logoUrl: _str(v['logoUrl']),
      postedAsApp: v['postedAsApp'] == true,
    );
  }

  final String name;
  final String? logoUrl;
  final bool postedAsApp;
}

class PollOptionData {
  PollOptionData({
    required this.digest,
    required this.html,
    this.voteCount,
    this.voters = const [],
  });

  factory PollOptionData.fromJson(Json j) => PollOptionData(
    digest: _str(j['digest']) ?? '',
    html: _str(j['html']) ?? '',
    voteCount: _intOrNull(j['voteCount']),
    voters: _list(j['voters'], UserSummary.fromJson),
  );

  final String digest;
  final String html;
  final int? voteCount;
  final List<UserSummary> voters;
}

/// `Poll`: a poll with its options, the viewer's votes and what they may do.
class PollData {
  PollData({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    this.closeAt,
    required this.results,
    this.votersVisible = false,
    this.min,
    this.max,
    this.voterCount,
    required this.options,
    required this.myVotes,
    required this.can,
  });

  factory PollData.fromJson(Json j) => PollData(
    id: _int(j['id']),
    name: _str(j['name']) ?? '',
    type: _str(j['type']) ?? 'regular',
    status: _str(j['status']) ?? 'open',
    closeAt: _date(j['closeAt']),
    results: _str(j['results']) ?? 'always',
    votersVisible: j['votersVisible'] == true,
    min: _intOrNull(j['min']),
    max: _intOrNull(j['max']),
    voterCount: _intOrNull(j['voterCount']),
    options: _list(j['options'], PollOptionData.fromJson),
    myVotes: [
      if (j['myVotes'] is List)
        for (final v in j['myVotes'] as List)
          if (v is String) v,
    ],
    can: _can(j['can']),
  );

  final int id;
  final String name;
  final String type;
  final String status;
  final DateTime? closeAt;
  final String results;
  final bool votersVisible;
  final int? min;
  final int? max;
  final int? voterCount;
  final List<PollOptionData> options;
  final List<String> myVotes;
  final Map<String, bool> can;

  bool get isMultiple => type == 'multiple';
  bool get isClosed => status == 'closed';
  bool get voted => myVotes.isNotEmpty;
  bool get canVote => can['vote'] == true;
}

class AppCardAction {
  AppCardAction({
    required this.id,
    required this.label,
    required this.style,
    this.confirm,
  });

  factory AppCardAction.fromJson(Json j) => AppCardAction(
    id: _str(j['id']) ?? '',
    label: _str(j['label']) ?? '',
    style: _str(j['style']) ?? 'secondary',
    confirm: _str(j['confirm']),
  );

  final String id;
  final String label;
  final String style;
  final String? confirm;
}

/// `AppCard`: a connected app's live card on a post.
class AppCardData {
  AppCardData(this.raw);

  factory AppCardData.fromJson(Object? v) => AppCardData(_map(v));

  final Json raw;

  String get title => _str(raw['title']) ?? '';
  String? get subtitle => _str(raw['subtitle']);
  String? get badgeText => _str(_map(raw['badge'])['text']);
  String get badgeTone => _str(_map(raw['badge'])['tone']) ?? 'neutral';
  List<MapEntry<String, String>> get fields => [
    for (final f in _list(raw['fields'], (j) => j))
      MapEntry(_str(f['label']) ?? '', _str(f['value']) ?? ''),
  ];
  String? get body => _str(raw['body']);
  List<AppCardAction> get actions =>
      _list(raw['actions'], AppCardAction.fromJson);
  String? get linkLabel => _str(_map(raw['link'])['label']);
  String? get linkUrl => _str(_map(raw['link'])['url']);
  String get appName => _str(_map(raw['app'])['name']) ?? '';
  String? get appLogoUrl => _str(_map(raw['app'])['logoUrl']);
  DateTime? get updatedAt => _date(raw['updatedAt']);
}

class CardActionResult {
  CardActionResult({required this.appCard, this.message});

  factory CardActionResult.fromJson(Json j) => CardActionResult(
    appCard: AppCardData.fromJson(j['appCard']),
    message: _str(j['message']),
  );

  final AppCardData appCard;
  final String? message;
}

/// One row of `GET /posts/{id}/reactions`.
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

class CustomEmoji {
  CustomEmoji({required this.id, required this.shortcode, required this.url});

  factory CustomEmoji.fromJson(Json j) => CustomEmoji(
    id: _int(j['id']),
    shortcode: _str(j['shortcode']) ?? '',
    url: _str(j['url']) ?? '',
  );

  final int id;
  final String shortcode;
  final String url;
}

class GroupRule {
  GroupRule({required this.id, required this.position, required this.title});

  factory GroupRule.fromJson(Json j) => GroupRule(
    id: _int(j['id']),
    position: _int(j['position']),
    title: _str(j['title']) ?? '',
  );

  final int id;
  final int position;
  final String title;
}

class DocumentFolder {
  DocumentFolder({required this.id, required this.name});

  factory DocumentFolder.fromJson(Json j) => DocumentFolder(
    id: _int(j['id']),
    name: _str(j['name']) ?? _str(j['title']) ?? '',
  );

  final int id;
  final String name;
}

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

/// `LinkPreview`: one of several kinds; every kind has `url` and `kind`.
class LinkPreviewData {
  LinkPreviewData(this.raw);

  final Json raw;

  String get url => _str(raw['url']) ?? '';
  String get kind => _str(raw['kind']) ?? '';

  /// The headline: an external page's title, a group's or event's name, a
  /// post's excerpt, a person's name, a document's title.
  String? get title =>
      _str(raw['title']) ??
      _str(raw['name']) ??
      _str(raw['excerpt']) ??
      _str(raw['groupName']);

  String? get description =>
      _str(raw['description']) ??
      (kind == 'post' ? _str(raw['groupName']) : null);
  String? get imageUrl => _str(raw['imageUrl']);
  String? get siteName => _str(raw['siteName']);

  static const drawable = {
    'external',
    'group',
    'invite',
    'document',
    'profile',
    'event',
    'post',
  };
}

/// `UploadLimits` from `GET /meta`.
class UploadLimits {
  UploadLimits({
    required this.maxImageSizeKb,
    required this.maxVideoSizeKb,
    required this.maxAttachmentSizeKb,
    required this.videoExtensions,
    required this.videoHost,
    required this.videoTus,
  });

  factory UploadLimits.fromJson(Json j) => UploadLimits(
    maxImageSizeKb: _int(j['maxImageSizeKb']),
    maxVideoSizeKb: _int(j['maxVideoSizeKb']),
    maxAttachmentSizeKb: _int(j['maxAttachmentSizeKb']),
    videoExtensions: [
      if (j['videoExtensions'] is List)
        for (final e in j['videoExtensions'] as List)
          if (e is String) e.toLowerCase().replaceFirst('.', ''),
    ],
    videoHost: _str(j['videoHost']) ?? 'local',
    videoTus: j['videoTus'] is bool
        ? j['videoTus'] as bool
        : _str(j['videoHost']) == 'bunny',
  );

  final int maxImageSizeKb;
  final int maxVideoSizeKb;
  final int maxAttachmentSizeKb;
  final List<String> videoExtensions;
  final String videoHost;
  final bool videoTus;
}

/// `VideoUploadTicket` from `POST /uploads/video`.
class VideoTicket {
  VideoTicket({
    required this.upload,
    required this.endpoint,
    required this.expires,
    required this.headers,
  });

  factory VideoTicket.fromJson(Json j) {
    final tus = _map(j['tus']);
    return VideoTicket(
      upload: Upload.fromJson(_map(j['upload'])),
      endpoint: _str(tus['endpoint']) ?? '',
      expires: _int(tus['expires']),
      headers: {
        for (final e in _map(tus['headers']).entries)
          if (e.value != null) e.key: '${e.value}',
      },
    );
  }

  final Upload upload;
  final String endpoint;

  /// Unix seconds.
  final int expires;
  final Map<String, String> headers;
}

/// A person the composer can mention (`UserSearchResult`).
class MentionCandidate {
  MentionCandidate({required this.id, required this.name, this.avatar});

  factory MentionCandidate.fromJson(Json j) => MentionCandidate(
    id: _int(j['id']),
    name: _str(j['name']) ?? '',
    avatar: Avatar.fromJson(j['avatar']),
  );

  final int id;
  final String name;
  final Avatar? avatar;
}
