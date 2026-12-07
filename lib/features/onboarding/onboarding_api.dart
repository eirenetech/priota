import 'package:priota/core/api/api_client.dart';
import 'package:priota/core/api/models.dart';
import 'package:priota/features/invitations/models.dart';

Json _data(ApiResponse res) =>
    res.data is Json ? res.data as Json : const <String, dynamic>{};

List<Json> _list(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const <Json>[];

/// `Welcome` (`GET /me/welcome`): who invited me, and what they recommend.
class Welcome {
  Welcome({this.inviter, this.groups = const []});

  factory Welcome.fromJson(Json j) => Welcome(
    inviter: Inviter.maybe(j['inviter']),
    groups: RecommendedGroup.list(j['groups']),
  );

  final Inviter? inviter;
  final List<RecommendedGroup> groups;
}

/// The rule as the reader meets it: `Me.verification` signed in, or
/// `GET /meta`'s `verification` signed out (OSO-1577).
class VerificationRule {
  VerificationRule({
    this.isVerified = false,
    this.requiredFrom,
    this.enforced = false,
  });

  factory VerificationRule.fromJson(Object? v) {
    final j = v is Json ? v : const <String, dynamic>{};
    return VerificationRule(
      isVerified: j['isVerified'] == true,
      requiredFrom: j['requiredFrom'] is String
          ? j['requiredFrom'] as String
          : null,
      enforced: j['enforced'] == true,
    );
  }

  /// From the signed-in `Me`, or null when it carries none.
  static VerificationRule? ofMe(Me? me) {
    final v = me?.raw['verification'];
    return v is Json ? VerificationRule.fromJson(v) : null;
  }

  final bool isVerified;

  /// `YYYY-MM-DD`, or null while no date is set.
  final String? requiredFrom;
  final bool enforced;

  /// The date has passed and they are not verified: joins are kept.
  bool get readOnly => enforced && !isVerified;
}

/// `MyIdentityVerification` (`GET /me/verification`).
class MyVerification {
  MyVerification({
    required this.raw,
    this.isVerified = false,
    this.request,
    this.heldJoinGroups = const [],
    this.heldConversationNames = const [],
    this.heldGroupCreations = const [],
  });

  factory MyVerification.fromJson(Json j) => MyVerification(
    raw: j,
    isVerified: j['isVerified'] == true,
    request: j['request'] is Json ? j['request'] as Json : null,
    heldJoinGroups: _list(j['heldJoins'])
        .map((h) => h['group'])
        .whereType<Json>()
        .map(GroupSummary.fromJson)
        .toList(),
    heldConversationNames: _list(j['heldConversationJoins'])
        .map((h) => h['conversation'])
        .whereType<Json>()
        .map((c) => c['name'] is String ? c['name'] as String : null)
        .toList(),
    heldGroupCreations: _list(j['heldGroupCreations'])
        .map((h) => h['groupName'])
        .whereType<String>()
        .toList(),
  );

  final Json raw;
  final bool isVerified;

  /// The open meeting request (`VerificationRequest`), if any.
  final Json? request;
  final List<GroupSummary> heldJoinGroups;

  /// Kept seats in group conversations; null for one without a name.
  final List<String?> heldConversationNames;
  final List<String> heldGroupCreations;

  /// Whether a join into [group] (its id or slug) is kept.
  bool keeps(String group) =>
      heldJoinGroups.any((g) => '${g.id}' == group || g.slug == group);
}

/// `VerificationCompleted`: what being verified ran (kept joins, kept
/// communities, kept conversation seats).
class VerificationCompleted {
  VerificationCompleted({
    this.joined = const [],
    this.requested = const [],
    this.created = const [],
    this.conversations = const [],
  });

  factory VerificationCompleted.fromJson(Object? v) {
    final j = v is Json ? v : const <String, dynamic>{};
    final joins = _list(j['joins']);
    GroupSummary? g(Json x) => GroupSummary.maybe(x['group']);
    return VerificationCompleted(
      joined: joins
          .where((x) => x['status'] == 'active')
          .map(g)
          .whereType<GroupSummary>()
          .toList(),
      requested: joins
          .where((x) => x['status'] == 'pending')
          .map(g)
          .whereType<GroupSummary>()
          .toList(),
      created: _list(j['createdGroups']).map(GroupSummary.fromJson).toList(),
      conversations: _list(j['conversationJoins'])
          .map((c) => c['conversation'])
          .whereType<Json>()
          .toList(),
    );
  }

  final List<GroupSummary> joined;
  final List<GroupSummary> requested;
  final List<GroupSummary> created;

  /// `{id, name}` of each conversation joined.
  final List<Json> conversations;
}

/// `GroupCreationPreview`.
class GroupCreationPreview {
  GroupCreationPreview({
    required this.groupName,
    this.groupDescription,
    this.privacyLevel = 'secret_group',
  });

  factory GroupCreationPreview.fromJson(Json j) => GroupCreationPreview(
    groupName: j['groupName'] is String ? j['groupName'] as String : '',
    groupDescription: j['groupDescription'] is String
        ? j['groupDescription'] as String
        : null,
    privacyLevel: j['privacyLevel'] is String
        ? j['privacyLevel'] as String
        : 'secret_group',
  );

  final String groupName;
  final String? groupDescription;
  final String privacyLevel;
}

/// Onboarding calls: the welcome, verification, and the launch page.
extension OnboardingApi on ApiClient {
  /// `GET /me/welcome`.
  Future<Welcome> welcome() async =>
      Welcome.fromJson(_data(await get('/me/welcome')));

  /// `POST /me/welcome/seen`: the welcome is shown once.
  Future<void> markWelcomeSeen() => post('/me/welcome/seen');

  /// `GET /meta`'s `verification`: the rule, as a signed-out page reads it.
  Future<VerificationRule> verificationPolicy() async =>
      VerificationRule.fromJson(_data(await get('/meta'))['verification']);

  /// `GET /me/verification`.
  Future<MyVerification> myVerification() async =>
      MyVerification.fromJson(_data(await get('/me/verification')));

  /// `POST /me/verification-request`: ask for the video meeting (for people
  /// without MitID). Answers the `VerificationRequest`.
  Future<Json> requestVerificationMeeting(String reason) async => _data(
    await post(
      '/me/verification-request',
      body: {'reason': reason, 'consent': true},
    ),
  );

  /// `POST /me/verification/complete-held`: runs whatever is still kept.
  Future<VerificationCompleted> completeHeld() async =>
      VerificationCompleted.fromJson(
        _data(await post('/me/verification/complete-held')),
      );

  /// `POST /group-creation-requests` (the launch page). Signed out: 202 with
  /// `null` and a code by mail. Signed in: the group (`GroupCreated`), or
  /// `groupCreationHeld` until verified.
  Future<Json?> requestGroupCreation({
    required String idempotencyKey,
    String? firstName,
    String? lastName,
    String? email,
    required String groupName,
    String? groupDescription,
    required String privacyLevel,
  }) async {
    final res = await post(
      '/group-creation-requests',
      headers: {'Idempotency-Key': idempotencyKey},
      body: {
        'firstName': ?firstName,
        'lastName': ?lastName,
        'email': ?email,
        'groupName': groupName,
        'groupDescription': groupDescription,
        'privacyLevel': privacyLevel,
      },
    );
    return res.data is Json ? res.data as Json : null;
  }

  /// `POST /group-creation-requests/preview`: spends nothing.
  Future<GroupCreationPreview> previewGroupCreation(String token) async =>
      GroupCreationPreview.fromJson(
        _data(
          await post(
            '/group-creation-requests/preview',
            body: {'token': token},
          ),
        ),
      );

  /// `POST /group-creation-requests/redeem`: the session and `redirect`
  /// (`GroupCreationSession`).
  Future<Json> redeemGroupCreation(String token) async => _data(
    await post('/group-creation-requests/redeem', body: {'token': token}),
  );

  /// `POST /group-creation-requests/redeem-code`.
  Future<Json> redeemGroupCreationCode(String email, String code) async =>
      _data(
        await post(
          '/group-creation-requests/redeem-code',
          body: {'email': email, 'code': code},
        ),
      );
}
