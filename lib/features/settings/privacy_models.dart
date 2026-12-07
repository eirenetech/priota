// Models for the privacy, connected apps and verification settings pages,
// parsed defensively from backend/openapi.json's shapes.

import 'package:priota/core/api/models.dart';

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;

String? _str(Object? v) => v is String ? v : null;

int _int(Object? v) => v is num ? v.toInt() : 0;

List<Json> _maps(Object? v) =>
    v is List ? v.whereType<Json>().toList() : const [];

/// `Block`: somebody the viewer has blocked.
class BlockedUser {
  BlockedUser({required this.user, this.createdAt});

  factory BlockedUser.fromJson(Json j) => BlockedUser(
    user: UserSummary.fromJson(j['user'] is Json ? j['user'] as Json : {}),
    createdAt: _date(j['createdAt']),
  );

  final UserSummary user;
  final DateTime? createdAt;
}

/// `DataExport`: `pending`, `ready`, `failed` or `expired`.
class DataExport {
  DataExport({
    required this.id,
    required this.status,
    this.filesize,
    this.requestedAt,
    this.completedAt,
    this.expiresAt,
  });

  factory DataExport.fromJson(Json j) => DataExport(
    id: _int(j['id']),
    status: _str(j['status']) ?? 'pending',
    filesize: j['filesize'] is num ? _int(j['filesize']) : null,
    requestedAt: _date(j['requestedAt']),
    completedAt: _date(j['completedAt']),
    expiresAt: _date(j['expiresAt']),
  );

  final int id;
  final String status;
  final int? filesize;
  final DateTime? requestedAt;
  final DateTime? completedAt;
  final DateTime? expiresAt;

  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';

  /// Ready and not yet expired: what can be downloaded.
  bool isDownloadable(DateTime now) =>
      status == 'ready' && expiresAt != null && expiresAt!.isAfter(now);
}

/// Which files go into an export (`CreateDataExportBodyInput.include`).
class DataExportInclude {
  const DataExportInclude({
    this.images = true,
    this.videos = true,
    this.files = true,
    this.videoOriginals = false,
  });

  final bool images;
  final bool videos;
  final bool files;
  final bool videoOriginals;

  DataExportInclude copyWith({
    bool? images,
    bool? videos,
    bool? files,
    bool? videoOriginals,
  }) => DataExportInclude(
    images: images ?? this.images,
    videos: videos ?? this.videos,
    files: files ?? this.files,
    videoOriginals: videoOriginals ?? this.videoOriginals,
  );

  Json toJson() => {
    'images': images,
    'videos': videos,
    'files': files,
    'videoOriginals': videoOriginals,
  };
}

/// `ConnectedAppConsent`: an app the person let sign them in with Theta.
class ConnectedAppConsent {
  ConnectedAppConsent({
    required this.slug,
    required this.name,
    this.logoUrl,
    this.description,
    this.disabled = false,
    required this.scopes,
    this.grantedAt,
  });

  factory ConnectedAppConsent.fromJson(Json j) {
    final app = j['app'] is Json ? j['app'] as Json : const <String, dynamic>{};
    final scopes = j['scopes'];
    return ConnectedAppConsent(
      slug: _str(app['slug']) ?? '',
      name: _str(app['name']) ?? '',
      logoUrl: _str(app['logoUrl']),
      description: _str(app['description']),
      disabled: app['disabled'] == true,
      scopes: scopes is List ? scopes.whereType<String>().toList() : const [],
      grantedAt: _date(j['grantedAt']),
    );
  }

  final String slug;
  final String name;
  final String? logoUrl;
  final String? description;
  final bool disabled;
  final List<String> scopes;
  final DateTime? grantedAt;
}

/// `VerificationProviderRef`: an organisation that can confirm a membership.
class VerificationProvider {
  VerificationProvider({
    required this.slug,
    required this.name,
    required this.shortName,
    required this.verifyLabel,
  });

  factory VerificationProvider.fromJson(Json j) => VerificationProvider(
    slug: _str(j['slug']) ?? '',
    name: _str(j['name']) ?? '',
    shortName: _str(j['shortName']) ?? _str(j['name']) ?? '',
    verifyLabel: _str(j['verifyLabel']) ?? _str(j['name']) ?? '',
  );

  final String slug;
  final String name;
  final String shortName;
  final String verifyLabel;
}

/// `MyVerification`: a membership confirmed by an organisation.
class MembershipVerification {
  MembershipVerification({
    required this.provider,
    this.verifiedAt,
    this.badge,
    required this.groups,
  });

  factory MembershipVerification.fromJson(Json j) => MembershipVerification(
    provider: VerificationProvider.fromJson(
      j['provider'] is Json ? j['provider'] as Json : {},
    ),
    verifiedAt: _date(j['verifiedAt']),
    badge: _str(j['badge']),
    groups: _maps(j['groups']).map(GroupSummary.fromJson).toList(),
  );

  final VerificationProvider provider;
  final DateTime? verifiedAt;
  final String? badge;
  final List<GroupSummary> groups;
}

/// A group conversation seat kept until the person is verified.
class HeldConversationJoin {
  HeldConversationJoin({required this.id, this.name});

  final int id;
  final String? name;
}

/// A community kept until the person is verified.
class HeldGroupCreation {
  HeldGroupCreation({required this.id, required this.groupName});

  final int id;
  final String groupName;
}

/// `MyIdentityVerification` (`GET /me/verification`): MitID or Theta status,
/// the rule's date, and what is kept until the person is verified.
class IdentityVerification {
  IdentityVerification({
    this.isVerified = false,
    this.method,
    this.requiredFrom,
    this.enforced = false,
    this.mitIdVerifiedAt,
    this.thetaVerifiedAt,
    this.hasRequest = false,
    this.heldJoins = const [],
    this.heldConversationJoins = const [],
    this.heldGroupCreations = const [],
  });

  factory IdentityVerification.fromJson(Json j) => IdentityVerification(
    isVerified: j['isVerified'] == true,
    method: _str(j['method']),
    requiredFrom: _str(j['requiredFrom']),
    enforced: j['enforced'] == true,
    mitIdVerifiedAt: _date(j['mitIdVerifiedAt']),
    thetaVerifiedAt: _date(j['thetaVerifiedAt']),
    hasRequest: j['request'] is Json,
    heldJoins: [
      for (final h in _maps(j['heldJoins']))
        if (h['group'] is Json) GroupSummary.fromJson(h['group'] as Json),
    ],
    heldConversationJoins: [
      for (final h in _maps(j['heldConversationJoins']))
        if (h['conversation'] is Json)
          HeldConversationJoin(
            id: _int((h['conversation'] as Json)['id']),
            name: _str((h['conversation'] as Json)['name']),
          ),
    ],
    heldGroupCreations: [
      for (final h in _maps(j['heldGroupCreations']))
        HeldGroupCreation(
          id: _int(h['id']),
          groupName: _str(h['groupName']) ?? '',
        ),
    ],
  );

  final bool isVerified;
  final String? method;

  /// `YYYY-MM-DD` from which verification is required, or null.
  final String? requiredFrom;
  final bool enforced;
  final DateTime? mitIdVerifiedAt;
  final DateTime? thetaVerifiedAt;
  final bool hasRequest;
  final List<GroupSummary> heldJoins;
  final List<HeldConversationJoin> heldConversationJoins;
  final List<HeldGroupCreation> heldGroupCreations;

  bool get hasHeld =>
      heldJoins.isNotEmpty ||
      heldConversationJoins.isNotEmpty ||
      heldGroupCreations.isNotEmpty;
}
