import 'package:priota/core/api/models.dart';

/// One signed-in device (`Session`): `GET /sessions`.
class SessionInfo {
  SessionInfo({
    required this.id,
    this.createdAt,
    this.lastSeenAt,
    this.expiresAt,
    this.userAgent,
    this.ipAddress,
    this.isCurrent = false,
    this.can = const {},
  });

  factory SessionInfo.fromJson(Json j) => SessionInfo(
    id: (j['id'] as num?)?.toInt() ?? 0,
    createdAt: _date(j['createdAt']),
    lastSeenAt: _date(j['lastSeenAt']),
    expiresAt: _date(j['expiresAt']),
    userAgent: j['userAgent'] is String ? j['userAgent'] as String : null,
    ipAddress: j['ipAddress'] is String ? j['ipAddress'] as String : null,
    isCurrent: j['isCurrent'] == true,
    can: {
      if (j['can'] is Json)
        for (final e in (j['can'] as Json).entries)
          if (e.value is bool) e.key: e.value as bool,
    },
  );

  final int id;
  final DateTime? createdAt;
  final DateTime? lastSeenAt;
  final DateTime? expiresAt;
  final String? userAgent;
  final String? ipAddress;
  final bool isCurrent;
  final Map<String, bool> can;

  /// Whether it may be signed out from here: `can.revoke` when the server
  /// says, otherwise any session but this one.
  bool get canRevoke => can['revoke'] ?? can['delete'] ?? !isCurrent;
}

/// What deleting the account takes with it (`AccountDeletionPreview`).
class DeletionPreview {
  DeletionPreview({
    required this.posts,
    required this.messages,
    required this.documents,
    required this.events,
    required this.soleAdminGroups,
    required this.lastSiteAdmin,
  });

  factory DeletionPreview.fromJson(Json j) => DeletionPreview(
    posts: _int(j['posts']),
    messages: _int(j['messages']),
    documents: _int(j['documents']),
    events: _int(j['events']),
    soleAdminGroups: [
      if (j['soleAdminGroups'] is List)
        for (final g in (j['soleAdminGroups'] as List).whereType<Json>())
          GroupSummary.fromJson(g),
    ],
    lastSiteAdmin: j['lastSiteAdmin'] == true,
  );

  final int posts;
  final int messages;
  final int documents;
  final int events;
  final List<GroupSummary> soleAdminGroups;
  final bool lastSiteAdmin;

  /// Deleting is refused up front (upstream `DeleteAccountDialog`).
  bool get blocked => soleAdminGroups.isNotEmpty || lastSiteAdmin;
}

/// The fields of `/me` this area reads that the core [Me] does not parse.
extension MeSettings on Me {
  /// `hasPassword`; missing (an older server) reads as true: asking for a
  /// password is the safe mistake.
  bool get hasPassword => raw['hasPassword'] != false;

  List<String> get experiments => _strings(raw['experiments']);
  List<String> get enabledExperiments => _strings(raw['enabledExperiments']);
}

List<String> _strings(Object? v) =>
    v is List ? v.whereType<String>().toList() : const [];

int _int(Object? v) => v is num ? v.toInt() : 0;

DateTime? _date(Object? v) =>
    v is String ? DateTime.tryParse(v)?.toLocal() : null;
