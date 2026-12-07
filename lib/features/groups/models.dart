// Models for the groups area that lib/core/api/models.dart does not have.
// Parsed defensively, like the core models: an additive API change never
// breaks a screen. The core `Group` is reused; `GroupX` reads the fields it
// does not parse from `Group.raw`.

import 'package:priota/core/api/models.dart';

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

/// A latitude/longitude pair (`Point` in the API).
class GeoPoint {
  const GeoPoint(this.lat, this.lng);

  static GeoPoint? maybe(Object? v) {
    if (v is! Json) return null;
    final lat = v['lat'], lng = v['lng'];
    if (lat is! num || lng is! num) return null;
    return GeoPoint(lat.toDouble(), lng.toDouble());
  }

  final double lat;
  final double lng;

  Json toJson() => {'lat': lat, 'lng': lng};
}

/// One of a group's ancestors (`GroupAncestor`), root first.
class GroupAncestor {
  GroupAncestor({
    required this.id,
    required this.slug,
    required this.name,
    this.depth = 0,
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

/// `GroupSidebarCard`: an info card on the group page.
class SidebarCard {
  SidebarCard({
    required this.kind,
    required this.title,
    required this.body,
    this.bodyBlocks,
    this.groups,
  });

  factory SidebarCard.fromJson(Json j) => SidebarCard(
    kind: _str(j['kind']) ?? 'text',
    title: _str(j['title']) ?? '',
    body: _str(j['body']) ?? '',
    bodyBlocks: j['bodyBlocks'] is List
        ? (j['bodyBlocks'] as List).whereType<Json>().toList()
        : null,
    groups: j['groups'] is List
        ? _list(j['groups'], GroupSummary.fromJson)
        : null,
  );

  final String kind;
  final String title;
  final String body;
  final List<Json>? bodyBlocks;
  final List<GroupSummary>? groups;
}

/// `JoinRequirement`: an identity provider the group requires.
class JoinRequirement {
  JoinRequirement({
    required this.slug,
    required this.name,
    required this.shortName,
    required this.verifyLabel,
    required this.signupLabel,
    required this.satisfied,
  });

  static JoinRequirement? maybe(Object? v) {
    if (v is! Json) return null;
    final p = _map(v['provider']);
    return JoinRequirement(
      slug: _str(p['slug']) ?? '',
      name: _str(p['name']) ?? '',
      shortName: _str(p['shortName']) ?? _str(p['name']) ?? '',
      verifyLabel: _str(p['verifyLabel']) ?? '',
      signupLabel: _str(p['signupLabel']) ?? '',
      satisfied: v['satisfied'] == true,
    );
  }

  final String slug;
  final String name;
  final String shortName;
  final String verifyLabel;
  final String signupLabel;
  final bool satisfied;
}

/// The fields of `Group` the core model does not parse.
extension GroupX on Group {
  String? get descriptionHtml => _str(raw['descriptionHtml']);
  String? get welcomeGreeting => _str(raw['welcomeGreeting']);
  List<String> get applicationQuestions => [
    if (raw['applicationQuestions'] is List)
      for (final q in raw['applicationQuestions'] as List)
        if (q is String && q.trim().isNotEmpty) q,
  ];
  List<SidebarCard> get sidebarCards =>
      _list(raw['sidebarCards'], SidebarCard.fromJson);
  List<GroupAncestor> get ancestors =>
      _list(raw['ancestors'], GroupAncestor.fromJson);
  GroupSummary? get parentGroup => GroupSummary.maybe(raw['parentGroup']);
  String? get baseLocation => _str(raw['baseLocation']);
  GeoPoint? get point => GeoPoint.maybe(raw['point']);
  String? get audience => _str(raw['audience']);
  int get subGroupCount => _int(raw['subGroupCount']);
  String get moderationMode => _str(raw['moderationMode']) ?? 'flag_mode';
  bool get allowAnonymousPosts => raw['allowAnonymousPosts'] == true;
  bool get customEmojisEnabled => raw['customEmojisEnabled'] != false;
  String get customEmojisWhoCanAdd =>
      _str(raw['customEmojisWhoCanAdd']) ?? 'admins_only';
  int get documentCount => _int(raw['documentCount']);
  int get customEmojiCount => _int(raw['customEmojiCount']);
  bool get isFavourite {
    final vm = raw['viewerMembership'];
    if (vm is Json && vm['isFavourite'] is bool) {
      return vm['isFavourite'] as bool;
    }
    return raw['isFavourite'] == true;
  }

  bool get isFollowing => raw['isFollowing'] == true;
  List<String> get hiddenTabs => [
    if (raw['hiddenTabs'] is List)
      for (final t in raw['hiddenTabs'] as List)
        if (t is String) t,
  ];
  JoinRequirement? get joinRequirement =>
      JoinRequirement.maybe(raw['joinRequirement']);
  Json? get pendingCounts =>
      raw['pendingCounts'] is Json ? raw['pendingCounts'] as Json : null;
  int get pendingTotal => [
    for (final v in (pendingCounts ?? const {}).values)
      if (v is num) v.toInt(),
  ].fold(0, (a, b) => a + b);
  DateTime? get createdAt => _date(raw['createdAt']);
  String? get coverThumbUrl =>
      _str(raw['coverThumbUrl2x']) ?? _str(raw['coverThumbUrl']);

  Json get _vm => _map(raw['viewerMembership']);
  bool get isInheritedMember => _vm['isInherited'] == true;
  DateTime? get suspendedUntil => _date(_vm['suspendedUntil']);

  /// An active, direct member (not one through a parent group).
  bool get isDirectMember => membershipStatus == 'active' && !isInheritedMember;
  bool get isPending => membershipStatus == 'pending';
  bool get isInvited => membershipStatus == 'invited';
  bool get isPrivate =>
      privacyLevel == 'private_group' || privacyLevel == 'secret_group';

  /// Follow/unfollow is offered on open public groups only.
  bool get isFollowable =>
      privacyLevel == 'public_group' &&
      (audience == null || audience == 'open');

  bool get canModerate => can['moderate'] == true;
  bool get canAdminister => can['administer'] == true;
}

/// `Membership`: a row in the member list or a request queue.
class MemberRow {
  MemberRow({
    required this.raw,
    required this.can,
    required this.user,
    required this.role,
    required this.status,
    this.isInherited = false,
    this.inheritedFrom,
    this.createdAt,
    this.suspendedUntil,
    this.applicationAnswers = const {},
    this.viaEventId,
    this.viaEventTitle,
  });

  factory MemberRow.fromJson(Json j) {
    final answers = j['applicationAnswers'];
    final via = j['viaEvent'];
    return MemberRow(
      raw: j,
      can: _can(j['can']),
      user: UserSummary.fromJson(_map(j['user'])),
      role: _str(j['role']) ?? 'member',
      status: _str(j['status']) ?? 'active',
      isInherited: j['isInherited'] == true,
      inheritedFrom: GroupSummary.maybe(j['inheritedFrom']),
      createdAt: _date(j['createdAt']),
      suspendedUntil: _date(j['suspendedUntil']),
      applicationAnswers: {
        if (answers is Json)
          for (final e in answers.entries)
            if (e.value != null) e.key: '${e.value}',
      },
      viaEventId: via is Json ? _intOrNull(via['id']) : null,
      viaEventTitle: via is Json ? _str(via['title']) : null,
    );
  }

  final Json raw;
  final Map<String, bool> can;
  final UserSummary user;
  final String role;
  final String status;
  final bool isInherited;
  final GroupSummary? inheritedFrom;
  final DateTime? createdAt;
  final DateTime? suspendedUntil;
  final Map<String, String> applicationAnswers;
  final int? viaEventId;
  final String? viaEventTitle;
}

/// `GroupRule`.
class GroupRule {
  GroupRule({
    required this.id,
    required this.position,
    required this.title,
    this.body,
  });

  factory GroupRule.fromJson(Json j) => GroupRule(
    id: _int(j['id']),
    position: _int(j['position']),
    title: _str(j['title']) ?? '',
    body: _str(j['body']),
  );

  final int id;
  final int position;
  final String title;
  final String? body;
}

/// `GET /groups/{ref}/membership/leave-preview`.
class LeavePreview {
  LeavePreview(this.alsoLeaves);

  factory LeavePreview.fromJson(Json j) =>
      LeavePreview(_list(j['alsoLeaves'], GroupSummary.fromJson));

  final List<GroupSummary> alsoLeaves;
}

/// A document in a group's shelf (`Document`, `DocumentDetail`).
class GroupDocument {
  GroupDocument({
    required this.raw,
    required this.can,
    required this.id,
    required this.title,
    required this.uploadId,
    required this.filename,
    this.extension,
    required this.filesize,
    required this.url,
    this.uploadedBy,
    this.folderId,
    this.folderName,
    this.createdAt,
    this.group,
  });

  factory GroupDocument.fromJson(Json j) {
    final folder = j['folder'];
    return GroupDocument(
      raw: j,
      can: _can(j['can']),
      id: _int(j['id']),
      title: _str(j['title']) ?? _str(j['filename']) ?? '',
      uploadId: _int(j['uploadId']),
      filename: _str(j['filename']) ?? '',
      extension: _str(j['extension']),
      filesize: _int(j['filesize']),
      url: _str(j['url']) ?? '',
      uploadedBy: UserSummary.maybe(j['uploadedBy']),
      folderId: folder is Json ? _intOrNull(folder['id']) : null,
      folderName: folder is Json ? _str(folder['name']) : null,
      createdAt: _date(j['createdAt']),
      group: GroupSummary.maybe(j['group']),
    );
  }

  final Json raw;
  final Map<String, bool> can;
  final int id;
  final String title;
  final int uploadId;
  final String filename;
  final String? extension;
  final int filesize;
  final String url;
  final UserSummary? uploadedBy;
  final int? folderId;
  final String? folderName;
  final DateTime? createdAt;
  final GroupSummary? group;
}

/// `DocumentFolder`.
class DocumentFolder {
  DocumentFolder({
    required this.id,
    required this.name,
    required this.documentCount,
  });

  factory DocumentFolder.fromJson(Json j) => DocumentFolder(
    id: _int(j['id']),
    name: _str(j['name']) ?? '',
    documentCount: _int(j['documentCount']),
  );

  final int id;
  final String name;
  final int documentCount;
}

/// `CustomEmoji`.
class CustomEmoji {
  CustomEmoji({
    required this.id,
    required this.shortcode,
    required this.url,
    this.createdBy,
    this.can = const {},
  });

  factory CustomEmoji.fromJson(Json j) => CustomEmoji(
    id: _int(j['id']),
    shortcode: _str(j['shortcode']) ?? '',
    url: _str(j['url']) ?? '',
    createdBy: UserSummary.maybe(j['createdBy']),
    can: _can(j['can']),
  );

  final int id;
  final String shortcode;
  final String url;
  final UserSummary? createdBy;
  final Map<String, bool> can;
}

/// `ShortcodeAvailability`.
class ShortcodeAvailability {
  ShortcodeAvailability({required this.available, this.conflict});

  factory ShortcodeAvailability.fromJson(Json j) => ShortcodeAvailability(
    available: j['available'] == true,
    conflict: _str(j['conflict']),
  );

  final bool available;

  /// `standard`, `group`, `invalid` or null.
  final String? conflict;
}

/// `GroupAttachment`: an image or video in the group's gallery.
class GroupMedia {
  GroupMedia({
    required this.id,
    required this.kind,
    required this.status,
    this.url,
    this.grid,
    this.display,
    this.posterUrl,
    required this.filename,
    this.altText,
    required this.postId,
    this.postTitle,
    this.createdAt,
    this.author,
  });

  factory GroupMedia.fromJson(Json j) {
    final r = _map(j['renditions']);
    return GroupMedia(
      id: _int(j['id']),
      kind: _str(j['kind']) ?? 'file',
      status: _str(j['status']) ?? 'ready',
      url: _str(j['url']),
      grid: _str(r['grid']),
      display: _str(r['display']),
      posterUrl: _str(j['posterUrl']),
      filename: _str(j['filename']) ?? '',
      altText: _str(j['altText']),
      postId: _int(j['postId']),
      postTitle: _str(j['postTitle']),
      createdAt: _date(j['createdAt']),
      author: UserSummary.maybe(j['author']),
    );
  }

  final int id;
  final String kind;
  final String status;
  final String? url;
  final String? grid;
  final String? display;
  final String? posterUrl;
  final String filename;
  final String? altText;
  final int postId;
  final String? postTitle;
  final DateTime? createdAt;
  final UserSummary? author;

  bool get isImage => kind == 'image';
  bool get isVideo => kind == 'video';
  bool get isShowable =>
      status == 'ready' && url != null && (isImage || isVideo);
}

/// `NearbyGroups` (`GET /groups/near`).
class NearbyGroups {
  NearbyGroups({
    this.origin,
    this.approximate = false,
    required this.near,
    required this.inYourArea,
  });

  factory NearbyGroups.fromJson(Json j) {
    final origin = j['origin'];
    return NearbyGroups(
      origin: origin is Json ? GeoPoint.maybe(origin['point']) : null,
      approximate: origin is Json && origin['approximate'] == true,
      near: [
        for (final n in (j['near'] is List ? j['near'] as List : const []))
          if (n is Json && n['group'] is Json)
            (
              group: Group.fromJson(n['group'] as Json),
              distanceM: n['distanceM'] is num
                  ? (n['distanceM'] as num).toDouble()
                  : 0.0,
            ),
      ],
      inYourArea: _list(j['inYourArea'], Group.fromJson),
    );
  }

  final GeoPoint? origin;
  final bool approximate;
  final List<({Group group, double distanceM})> near;
  final List<Group> inYourArea;
}

/// `GroupPoint` (`GET /group-points`) and `GroupMapPoint`.
class GroupPin {
  GroupPin({
    required this.id,
    required this.slug,
    required this.name,
    this.imageUrl,
    this.cardImageUrl,
    this.point,
  });

  factory GroupPin.fromJson(Json j) => GroupPin(
    id: _int(j['id']),
    slug: _str(j['slug']) ?? '${j['id']}',
    name: _str(j['name']) ?? '',
    imageUrl: _str(j['imageUrl2x']) ?? _str(j['imageUrl']),
    cardImageUrl: _str(j['cardImageUrl2x']),
    point: GeoPoint.maybe(j['point']),
  );

  final int id;
  final String slug;
  final String name;
  final String? imageUrl;
  final String? cardImageUrl;
  final GeoPoint? point;
}

/// `GroupLocation` (`GET /group-locations`): how many groups at a place.
class GroupPlace {
  GroupPlace({required this.location, required this.groupCount, this.group});

  factory GroupPlace.fromJson(Json j) => GroupPlace(
    location: _str(j['location']),
    groupCount: _int(j['groupCount']),
    group: j['group'] is Json ? GroupPin.fromJson(j['group'] as Json) : null,
  );

  final String? location;
  final int groupCount;
  final GroupPin? group;
}

/// `GET /group-count`.
class GroupCount {
  GroupCount({required this.total, required this.withoutLocation});

  factory GroupCount.fromJson(Json j) => GroupCount(
    total: _int(j['total']),
    withoutLocation: _int(j['withoutLocation']),
  );

  final int total;
  final int withoutLocation;
}

/// `GroupInviteLink`.
class GroupInviteLink {
  GroupInviteLink({required this.id, this.joinCount = 0});

  factory GroupInviteLink.fromJson(Json j) =>
      GroupInviteLink(id: _int(j['id']), joinCount: _int(j['joinCount']));

  final int id;
  final int joinCount;
}

/// The account-wide defaults the group bell resolves against
/// (`GET /me/notification-preferences`), and this group's override.
class GroupNotificationState {
  GroupNotificationState({
    required this.postsDefault,
    required this.digestDefault,
    this.override,
  });

  final bool postsDefault;
  final bool digestDefault;
  final Json? override;

  static GroupNotificationState fromPrefs(Json prefs, int groupId) {
    Json? override;
    final list = prefs['groupOverrides'];
    if (list is List) {
      for (final o in list.whereType<Json>()) {
        if (_int(o['groupId']) == groupId) override = o;
      }
    }
    return GroupNotificationState(
      postsDefault:
          prefs['pushPosts'] == true ||
          prefs['emailPosts'] == true ||
          prefs['inAppPosts'] == true,
      digestDefault: prefs['dailyDigest'] == true,
      override: override,
    );
  }

  GroupNotificationState withOverride(Json? o) => GroupNotificationState(
    postsDefault: postsDefault,
    digestDefault: digestDefault,
    override: o,
  );

  bool get muted => override?['muted'] == true;

  bool? _o(String k) => override?[k] is bool ? override![k] as bool : null;

  bool get posts => muted ? false : (_o('postsOverride') ?? postsDefault);
  bool get comments => muted ? false : (_o('commentsOverride') ?? postsDefault);
  bool get events => muted ? false : (_o('eventsOverride') ?? false);
  bool get digest => muted ? false : (_o('digestOverride') ?? digestDefault);
  bool get aboutMe => muted ? false : _o('aboutMeOverride') != false;

  /// `lydloes` (nothing), `mig` (only about me) or `tilpasset`.
  String get summary {
    if (posts || comments || events) return 'tilpasset';
    if (aboutMe) return 'mig';
    return 'lydloes';
  }

  /// The body for `PUT /me/notification-preferences/groups/{ref}`, starting
  /// from what is shown now (a muted override shows everything off).
  Json body() => {
    'muted': false,
    'postsOverride': muted ? false : _o('postsOverride'),
    'commentsOverride': muted ? false : _o('commentsOverride'),
    'eventsOverride': muted ? false : _o('eventsOverride'),
    'digestOverride': muted ? false : _o('digestOverride'),
    'aboutMeOverride': muted ? false : _o('aboutMeOverride'),
    'pushOverride': _o('pushOverride'),
    'emailOverride': _o('emailOverride'),
  };
}
