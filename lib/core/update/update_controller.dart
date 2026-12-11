// Priota's own update check: asks GitHub for the newest release and tells the
// reader when it is newer than this build. Linux and Android only, the
// platforms with a release to download. The request carries no account, token
// or device data; GitHub sees the IP address, as with any download. The
// reader can switch it off (Indstillinger → Opdateringer).

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// This build's version. Kept equal to pubspec.yaml's by a test
/// (test/core/update_test.dart): raise both together.
const String kAppVersion = '1.0.5';

/// The newest release, as GitHub's API names it.
const String kLatestReleaseApi =
    'https://api.github.com/repos/eirenetech/priota/releases/latest';

/// All releases, for a link when the API cannot be reached.
const String kReleasesPage = 'https://github.com/eirenetech/priota/releases';

/// `1.2.3` (or `v1.2.3`) as numbers; null when it is not a version.
List<int>? parseVersion(String text) {
  final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$').firstMatch(text.trim());
  if (m == null) return null;
  return [for (var i = 1; i <= 3; i++) int.parse(m.group(i)!)];
}

/// Whether [candidate] is a later version than [current].
bool isNewerVersion(String candidate, String current) {
  final a = parseVersion(candidate);
  final b = parseVersion(current);
  if (a == null || b == null) return false;
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

/// A release on GitHub: its version, its page, and the file for this
/// platform when it has one.
@immutable
class ReleaseInfo {
  const ReleaseInfo({
    required this.version,
    required this.pageUrl,
    this.downloadUrl,
  });

  final String version;
  final String pageUrl;

  /// The APK on Android; null elsewhere (the page says how to install).
  final String? downloadUrl;

  /// Where "Hent" goes.
  String get getUrl => downloadUrl ?? pageUrl;

  Map<String, Object?> toJson() => {
    'version': version,
    'page': pageUrl,
    'download': downloadUrl,
  };

  static ReleaseInfo? fromJson(Object? json) {
    if (json is! Map) return null;
    final version = json['version'];
    final page = json['page'];
    final download = json['download'];
    if (version is! String || page is! String) return null;
    if (parseVersion(version) == null) return null;
    return ReleaseInfo(
      version: version,
      pageUrl: page,
      downloadUrl: download is String ? download : null,
    );
  }

  /// From `GET /repos/{owner}/{repo}/releases/latest`.
  static ReleaseInfo? fromGitHub(Object? json, TargetPlatform platform) {
    if (json is! Map) return null;
    if (json['draft'] == true || json['prerelease'] == true) return null;
    final tag = json['tag_name'];
    final page = json['html_url'];
    if (tag is! String || page is! String) return null;
    final numbers = parseVersion(tag);
    if (numbers == null || !_isGitHubUrl(page)) return null;
    String? apk;
    final assets = json['assets'];
    if (platform == TargetPlatform.android && assets is List) {
      for (final a in assets) {
        if (a is! Map) continue;
        final name = a['name'];
        final url = a['browser_download_url'];
        if (name is String &&
            name.endsWith('-android.apk') &&
            url is String &&
            _isGitHubUrl(url)) {
          apk = url;
          break;
        }
      }
    }
    return ReleaseInfo(
      version: numbers.join('.'),
      pageUrl: page,
      downloadUrl: apk,
    );
  }

  /// Only links on github.com are followed, whatever the answer says.
  static bool _isGitHubUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host == 'github.com';
  }
}

enum UpdateStatus {
  /// Not asked since the app started.
  idle,
  checking,

  /// The newest release is this one (or older).
  upToDate,

  /// A newer release: [UpdateController.latest].
  available,

  /// GitHub could not be reached or answered something else.
  failed,
}

/// Whether there is a newer Priota, checked at most once in
/// [UpdateController.interval] while switched on.
class UpdateController extends ChangeNotifier {
  UpdateController({
    http.Client Function()? client,
    this._platform,
    DateTime Function()? now,
    this.currentVersion = kAppVersion,
  }) : _client = client ?? http.Client.new,
       _now = now ?? DateTime.now;

  /// Off: for tests and screens that are built without a check.
  factory UpdateController.none() =>
      UpdateController(platform: TargetPlatform.iOS);

  static const enabledKey = 'priota_update_check';
  static const lastCheckKey = 'priota_update_last_check';
  static const latestKey = 'priota_update_latest';
  static const dismissedKey = 'priota_update_dismissed';

  /// Between automatic checks.
  static const interval = Duration(hours: 20);

  final http.Client Function() _client;
  final TargetPlatform? _platform;
  final DateTime Function() _now;
  final String currentVersion;

  TargetPlatform get platform => _platform ?? defaultTargetPlatform;

  /// A platform Priota is released for.
  bool get supported =>
      !kIsWeb &&
      (platform == TargetPlatform.linux || platform == TargetPlatform.android);

  bool _enabled = true;
  bool _loaded = false;
  bool _disposed = false;
  DateTime? _lastCheck;
  ReleaseInfo? _latest;
  String? _dismissed;
  UpdateStatus _status = UpdateStatus.idle;
  Future<void>? _loading;
  Future<void>? _checking;

  /// Automatic checks switched on (the default).
  bool get enabled => _enabled;
  bool get loaded => _loaded;
  UpdateStatus get status => _status;
  DateTime? get lastCheck => _lastCheck;

  /// The newer release, when there is one.
  ReleaseInfo? get available {
    final l = _latest;
    return l != null && isNewerVersion(l.version, currentVersion) ? l : null;
  }

  /// A newer release the reader has not put away: the feed's card.
  ReleaseInfo? get nudge {
    final a = available;
    return a != null && _enabled && a.version != _dismissed ? a : null;
  }

  /// Reads the saved state and, when it is time, asks GitHub.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(enabledKey) ?? true;
      final last = prefs.getInt(lastCheckKey);
      _lastCheck = last == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(last);
      final saved = prefs.getString(latestKey);
      _latest = saved == null ? null : ReleaseInfo.fromJson(_decode(saved));
      _dismissed = prefs.getString(dismissedKey);
    } catch (_) {
      // Unreadable preferences: the defaults.
    }
    _loaded = true;
    if (_latest != null) {
      _status = available != null
          ? UpdateStatus.available
          : UpdateStatus.upToDate;
    }
    _notify();
    final last = _lastCheck;
    if (_enabled &&
        supported &&
        (last == null || _now().difference(last).abs() >= interval)) {
      await check();
    }
  }

  /// Asks GitHub now (the settings page's "Tjek nu", or [load]).
  Future<void> check() {
    if (!supported) return Future.value();
    return _checking ??= _check().whenComplete(() => _checking = null);
  }

  Future<void> _check() async {
    _status = UpdateStatus.checking;
    _notify();
    final client = _client();
    ReleaseInfo? found;
    try {
      final res = await client
          .get(
            Uri.parse(kLatestReleaseApi),
            headers: const {
              'Accept': 'application/vnd.github+json',
              'User-Agent': 'Priota',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (res.statusCode == 200) {
        found = ReleaseInfo.fromGitHub(_decode(res.body), platform);
      }
    } catch (_) {
      found = null;
    } finally {
      client.close();
    }
    if (_disposed) return;
    if (found == null) {
      _status = UpdateStatus.failed;
      _notify();
      return;
    }
    _latest = found;
    _lastCheck = _now();
    _status = available != null
        ? UpdateStatus.available
        : UpdateStatus.upToDate;
    _notify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(lastCheckKey, _lastCheck!.millisecondsSinceEpoch);
      await prefs.setString(latestKey, jsonEncode(found.toJson()));
    } catch (_) {
      // Asked again next start.
    }
  }

  /// Switches the automatic check on or off; on asks right away.
  Future<void> setEnabled(bool on) async {
    _enabled = on;
    _notify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(enabledKey, on);
    } catch (_) {
      // Kept for this session.
    }
    if (on) await check();
  }

  /// Puts the feed's card for this version away.
  Future<void> dismiss() async {
    final a = available;
    if (a == null) return;
    _dismissed = a.version;
    _notify();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(dismissedKey, a.version);
    } catch (_) {
      // Shown again next start.
    }
  }

  static Object? _decode(String s) {
    try {
      return jsonDecode(s);
    } on FormatException {
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class UpdateScope extends InheritedNotifier<UpdateController> {
  const UpdateScope({
    super.key,
    required UpdateController controller,
    required super.child,
  }) : super(notifier: controller);

  static UpdateController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UpdateScope>()?.notifier;

  /// Without listening (in callbacks).
  static UpdateController? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<UpdateScope>()?.notifier;
}
