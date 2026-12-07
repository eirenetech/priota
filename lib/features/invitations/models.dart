import 'package:priota/core/api/models.dart';

String _s(Object? v) => v is String ? v : '';
String? _sn(Object? v) => v is String && v.isNotEmpty ? v : null;
int _i(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);
List<Json> _list(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const <Json>[];

/// `Inviter`: who sent an invitation.
class Inviter {
  Inviter({required this.name, required this.avatar});

  factory Inviter.fromJson(Json j) =>
      Inviter(name: _s(j['name']), avatar: Avatar.fromJson(j['avatar']));

  static Inviter? maybe(Object? v) => v is Json ? Inviter.fromJson(v) : null;

  final String name;
  final Avatar avatar;
}

/// `InviteChainGroup`: a parent group a join also joins.
class InviteChainGroup {
  InviteChainGroup({required this.id, required this.slug, required this.name});

  factory InviteChainGroup.fromJson(Json j) => InviteChainGroup(
    id: _i(j['id']),
    slug: _sn(j['slug']) ?? '${j['id']}',
    name: _s(j['name']),
  );

  static List<InviteChainGroup> list(Object? v) =>
      _list(v).map(InviteChainGroup.fromJson).toList();

  final int id;
  final String slug;
  final String name;
}

/// `PublicInvite` (`GET /invites/token/{token}`): a personal group
/// invitation, as its holder may see it.
class PublicInvite {
  PublicInvite({
    required this.raw,
    required this.groupName,
    required this.groupSlug,
    this.groupDescriptionHtml,
    this.groupCoverImageUrl,
    this.inviter,
    this.email,
    this.isExistingUser = false,
    this.alreadyMember = false,
    this.alsoJoins = const [],
  });

  factory PublicInvite.fromJson(Json j) => PublicInvite(
    raw: j,
    groupName: _s(j['groupName']),
    groupSlug: _s(j['groupSlug']),
    groupDescriptionHtml: _sn(j['groupDescriptionHtml']),
    groupCoverImageUrl: _sn(j['groupCoverImageUrl']),
    inviter: Inviter.maybe(j['inviter']),
    email: _sn(j['email']),
    isExistingUser: j['isExistingUser'] == true,
    alreadyMember: j['alreadyMember'] == true,
    alsoJoins: InviteChainGroup.list(j['alsoJoins']),
  );

  final Json raw;
  final String groupName;
  final String groupSlug;
  final String? groupDescriptionHtml;
  final String? groupCoverImageUrl;
  final Inviter? inviter;

  /// The address it was sent to.
  final String? email;

  /// The invitation names an account: signing in is the way.
  final bool isExistingUser;
  final bool alreadyMember;
  final List<InviteChainGroup> alsoJoins;
}

/// `InviteAccepted`: the group joined, and its parents joined with it.
class InviteAccepted {
  InviteAccepted({required this.group, this.alsoJoined = const []});

  factory InviteAccepted.fromJson(Json j) => InviteAccepted(
    group:
        GroupSummary.maybe(j['group']) ??
        GroupSummary(id: 0, slug: '', name: ''),
    alsoJoined: InviteChainGroup.list(j['alsoJoined']),
  );

  final GroupSummary group;
  final List<InviteChainGroup> alsoJoined;
}

/// `PublicGroupInviteLink` (`GET /invite-links/token/{token}`).
class PublicGroupInviteLink {
  PublicGroupInviteLink({
    required this.raw,
    required this.groupName,
    required this.groupSlug,
    required this.groupId,
    this.groupPrivacyLevel,
    this.groupCoverImageUrl,
    this.groupDescriptionHtml,
    this.inviter,
    this.alsoJoins = const [],
  });

  factory PublicGroupInviteLink.fromJson(Json j) => PublicGroupInviteLink(
    raw: j,
    groupName: _s(j['groupName']),
    groupSlug: _s(j['groupSlug']),
    groupId: _i(j['groupId']),
    groupPrivacyLevel: _sn(j['groupPrivacyLevel']),
    groupCoverImageUrl: _sn(j['groupCoverImageUrl']),
    groupDescriptionHtml: _sn(j['groupDescriptionHtml']),
    inviter: Inviter.maybe(j['inviter']),
    alsoJoins: InviteChainGroup.list(j['alsoJoins']),
  );

  final Json raw;
  final String groupName;
  final String groupSlug;
  final int groupId;
  final String? groupPrivacyLevel;
  final String? groupCoverImageUrl;
  final String? groupDescriptionHtml;
  final Inviter? inviter;
  final List<InviteChainGroup> alsoJoins;
}

/// `RecommendedGroup`: a group a personal link or the welcome recommends.
class RecommendedGroup {
  RecommendedGroup({
    required this.id,
    required this.slug,
    required this.name,
    required this.privacyLevel,
    this.coverImageUrl,
  });

  factory RecommendedGroup.fromJson(Json j) => RecommendedGroup(
    id: _i(j['id']),
    slug: _sn(j['slug']) ?? '${j['id']}',
    name: _s(j['name']),
    privacyLevel: _sn(j['privacyLevel']) ?? 'public_group',
    coverImageUrl: _sn(j['coverImageUrl']),
  );

  static List<RecommendedGroup> list(Object? v) =>
      _list(v).map(RecommendedGroup.fromJson).toList();

  final int id;
  final String slug;
  final String name;

  /// `public_group`, `private_group` or `secret_group`.
  final String privacyLevel;
  final String? coverImageUrl;
}

/// `PublicPersonalInviteLink` (`GET /personal-invite-links/token/{token}`).
class PublicPersonalInviteLink {
  PublicPersonalInviteLink({required this.inviter, this.groups = const []});

  factory PublicPersonalInviteLink.fromJson(Json j) => PublicPersonalInviteLink(
    inviter: Inviter.maybe(j['inviter']) ?? Inviter(name: '', avatar: Avatar()),
    groups: RecommendedGroup.list(j['groups']),
  );

  final Inviter inviter;
  final List<RecommendedGroup> groups;
}

/// `PublicConversationInviteLink`: a group conversation's link, as much of
/// it as a stranger may know.
class PublicConversationInviteLink {
  PublicConversationInviteLink({
    this.conversationName,
    this.inviter,
    this.participantCount = 0,
    this.alreadyParticipant = false,
    this.conversationId,
  });

  factory PublicConversationInviteLink.fromJson(Json j) =>
      PublicConversationInviteLink(
        conversationName: _sn(j['conversationName']),
        inviter: Inviter.maybe(j['inviter']),
        participantCount: _i(j['participantCount']),
        alreadyParticipant: j['alreadyParticipant'] == true,
        conversationId: j['conversationId'] is int
            ? j['conversationId'] as int
            : null,
      );

  final String? conversationName;
  final Inviter? inviter;
  final int participantCount;
  final bool alreadyParticipant;
  final int? conversationId;
}

/// `MessengerClaim`: one Messenger name's invitation.
class MessengerClaim {
  MessengerClaim({
    required this.groupId,
    required this.groupName,
    required this.authorName,
    required this.messageCount,
  });

  factory MessengerClaim.fromJson(Json j) => MessengerClaim(
    groupId: _i(j['groupId']),
    groupName: _s(j['groupName']),
    authorName: _s(j['authorName']),
    messageCount: _i(j['messageCount']),
  );

  final int groupId;
  final String groupName;
  final String authorName;
  final int messageCount;
}

/// `PersonalInviteLink`: one of my invitation links to Theta (no URL: ask
/// `POST /me/invite-links/{id}/link`).
class PersonalInviteLink {
  PersonalInviteLink({
    required this.id,
    this.label,
    this.groups = const [],
    this.signupCount = 0,
    this.notifySignups = true,
    this.createdAt,
  });

  factory PersonalInviteLink.fromJson(Json j) => PersonalInviteLink(
    id: _i(j['id']),
    label: _sn(j['label']),
    groups: _list(j['groups']).map(GroupSummary.fromJson).toList(),
    signupCount: _i(j['signupCount']),
    notifySignups: j['notifySignups'] != false,
    createdAt: DateTime.tryParse(_s(j['createdAt']))?.toLocal(),
  );

  final int id;
  final String? label;
  final List<GroupSummary> groups;
  final int signupCount;
  final bool notifySignups;
  final DateTime? createdAt;

  PersonalInviteLink copyWith({bool? notifySignups}) => PersonalInviteLink(
    id: id,
    label: label,
    groups: groups,
    signupCount: signupCount,
    notifySignups: notifySignups ?? this.notifySignups,
    createdAt: createdAt,
  );
}
