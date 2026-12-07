import 'package:priota/core/api/models.dart';

/// `PlatformMeta` as far as the info pages read it.
class PlatformInfo {
  PlatformInfo({
    this.serverVersion,
    this.serverCommit,
    this.serverBuiltAt,
    this.latestIos,
    this.latestAndroid,
    this.rankWeights,
  });

  factory PlatformInfo.fromJson(Object? v) {
    final j = v is Json ? v : const <String, dynamic>{};
    final release = j['release'] is Json ? j['release'] as Json : const {};
    final latest = j['latestApp'] is Json ? j['latestApp'] as Json : const {};
    final policy = j['policy'] is Json ? j['policy'] as Json : const {};
    final rank = policy['groupRank'] is Json
        ? policy['groupRank'] as Json
        : null;
    final weights = rank?['weights'];
    return PlatformInfo(
      serverVersion: release['version'] as String?,
      serverCommit: release['commit'] as String?,
      serverBuiltAt: release['builtAt'] is String
          ? DateTime.tryParse(release['builtAt'] as String)
          : null,
      latestIos: latest['ios'] as String?,
      latestAndroid: latest['android'] as String?,
      rankWeights: weights is Json
          ? {
              for (final e in weights.entries)
                if (e.value is num) e.key: e.value as num,
            }
          : null,
    );
  }

  final String? serverVersion;
  final String? serverCommit;
  final DateTime? serverBuiltAt;
  final String? latestIos;
  final String? latestAndroid;

  /// `policy.groupRank.weights`, in the server's order; null on an older
  /// server that does not send them.
  final Map<String, num>? rankWeights;
}
