import 'package:priota/core/api/models.dart';

String? _str(Object? v) => v is String ? v : null;
int _int(Object? v) => v is num ? v.toInt() : 0;
DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// `ProfileLink`: an address the person gave, with an optional title.
class ProfileLink {
  const ProfileLink({required this.url, this.label});

  factory ProfileLink.fromJson(Json j) =>
      ProfileLink(url: _str(j['url']) ?? '', label: _str(j['label']));

  final String url;
  final String? label;

  Json toJson() => {'url': url, 'label': label};
}

/// `ProfileGroup`: a group you share with the person.
class ProfileGroup {
  ProfileGroup({
    required this.id,
    required this.slug,
    required this.name,
    required this.role,
    this.coverImageUrl,
  });

  factory ProfileGroup.fromJson(Json j) => ProfileGroup(
    id: _int(j['id']),
    slug: _str(j['slug']) ?? '${j['id']}',
    name: _str(j['name']) ?? '',
    role: _str(j['role']) ?? 'member',
    coverImageUrl: _str(j['coverImageUrl']),
  );

  final int id;
  final String slug;
  final String name;

  /// member, moderator or admin.
  final String role;
  final String? coverImageUrl;
}

/// `VerificationBadge`: a membership confirmed by an organisation.
class ProfileVerificationBadge {
  ProfileVerificationBadge({
    required this.text,
    required this.providerSlug,
    required this.providerShortName,
  });

  factory ProfileVerificationBadge.fromJson(Json j) {
    final p = j['provider'] is Json ? j['provider'] as Json : const {};
    return ProfileVerificationBadge(
      text: _str(j['text']) ?? '',
      providerSlug: _str(p['slug']) ?? '',
      providerShortName: _str(p['shortName']) ?? '',
    );
  }

  final String text;
  final String providerSlug;
  final String providerShortName;
}

/// `UserProfile` (`GET /users/{id}`).
class UserProfile {
  UserProfile({
    required this.raw,
    required this.id,
    this.name,
    this.firstName,
    this.lastName,
    required this.avatar,
    this.coverUrl,
    this.bioText,
    this.baseLocation,
    required this.links,
    this.mitIdVerifiedAt,
    this.thetaVerifiedAt,
    required this.verificationBadges,
    required this.groups,
    required this.groupCount,
    required this.can,
    this.isBot = false,
  });

  factory UserProfile.fromJson(Json j) {
    List<T> list<T>(Object? v, T Function(Json) parse) =>
        v is List ? v.whereType<Json>().map(parse).toList() : <T>[];
    final can = j['can'] is Json ? j['can'] as Json : const {};
    return UserProfile(
      raw: j,
      id: _int(j['id']),
      name: _str(j['name']),
      firstName: _str(j['firstName']),
      lastName: _str(j['lastName']),
      avatar: Avatar.fromJson(j['avatar']),
      coverUrl: _str(j['coverUrl']),
      bioText: _str(j['bioText']),
      baseLocation: _str(j['baseLocation']),
      links: list(j['links'], ProfileLink.fromJson),
      mitIdVerifiedAt: _date(j['mitIdVerifiedAt']),
      thetaVerifiedAt: _date(j['thetaVerifiedAt']),
      verificationBadges: list(
        j['verificationBadges'],
        ProfileVerificationBadge.fromJson,
      ),
      groups: list(j['groups'], ProfileGroup.fromJson),
      groupCount: _int(j['groupCount']),
      can: {
        for (final e in can.entries)
          if (e.value is bool) e.key: e.value as bool,
      },
      isBot: j['isBot'] == true,
    );
  }

  final Json raw;
  final int id;
  final String? name;
  final String? firstName;
  final String? lastName;
  final Avatar avatar;
  final String? coverUrl;
  final String? bioText;
  final String? baseLocation;
  final List<ProfileLink> links;
  final DateTime? mitIdVerifiedAt;
  final DateTime? thetaVerifiedAt;
  final List<ProfileVerificationBadge> verificationBadges;
  final List<ProfileGroup> groups;
  final int groupCount;
  final Map<String, bool> can;
  final bool isBot;

  /// "This is me": the server's own `can.edit`, the rule `PATCH /me` enforces.
  bool get isOwn => can['edit'] ?? false;
  bool get canMessage => can['message'] ?? false;
  bool get canBlock => can['block'] ?? false;
  bool get canUnblock => can['unblock'] ?? false;
}

/// `UserMessaging` (`GET /users/{id}/messaging`): where "Send besked" goes.
class UserMessaging {
  UserMessaging({
    required this.canMessage,
    this.reason,
    this.conversationId,
    this.isRequest = false,
    this.leftConversationId,
  });

  factory UserMessaging.fromJson(Json j) => UserMessaging(
    canMessage: j['canMessage'] == true,
    reason: _str(j['reason']),
    conversationId: j['conversationId'] is num
        ? _int(j['conversationId'])
        : null,
    isRequest: j['isRequest'] == true,
    leftConversationId: j['leftConversationId'] is num
        ? _int(j['leftConversationId'])
        : null,
  );

  final bool canMessage;

  /// `no_shared_group`, `recipient_setting` or null.
  final String? reason;
  final int? conversationId;
  final bool isRequest;
  final int? leftConversationId;
}
