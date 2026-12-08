import 'dart:convert' show Utf8Decoder;
import 'dart:async';

import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:priota/theme/skin.dart';
import 'package:priota/theme/skin_catalog.dart';

/// The chosen skin (saved on this device), the catalog skins installed here,
/// and the catalog itself.
///
/// The catalog is read from `PRIOTA_SKIN_CATALOG_URL` when the build sets one
/// (`--dart-define=PRIOTA_SKIN_CATALOG_URL=https://…/catalog.json`, packages
/// next to it as `<id>.json`), otherwise from the catalog bundled with the
/// app (assets/skins/catalog/: Nordlys and Blommeklip, installed from the
/// start).
class SkinController extends ChangeNotifier {
  SkinController({Uri? catalogUri, this._client, AssetBundle? bundle})
    : _catalogUri = catalogUri ?? _configuredCatalog(),
      _bundle = bundle ?? rootBundle;

  static const _selectionKey = 'priota_skin';
  static const _installedKey = 'priota_skins_installed_v1';
  static const _bundled = 'assets/skins/catalog/';

  final Uri? _catalogUri;
  final http.Client? _client;
  final AssetBundle _bundle;

  Skin _skin = Skins.classic;
  final _installed = <String, CatalogSkin>{};

  Skin get skin => _skin;

  /// Priota's own skins, then the installed catalog skins.
  List<Skin> get available => [
    ...Skins.builtIns,
    for (final c in _installed.values) c.skin,
  ];

  bool isInstalled(CatalogSkin c) => _installed[c.id]?.matches(c) ?? false;

  /// Bundled catalog skins are installed from the start and cannot be
  /// removed; downloaded ones can.
  bool canRemove(Skin s) => !s.builtIn && !_bundledIds.contains(s.id);
  final _bundledIds = <String>{};

  Future<void> load() async {
    // The skins that ship with the app.
    try {
      for (final c in parseCatalog(
        await _bundle.loadString('${_bundled}catalog.json'),
      )) {
        final pkg = CatalogSkin.fromPackage(
          await _bundle.loadString('$_bundled${c.id}.json'),
        );
        _installed[pkg.id] = pkg;
        _bundledIds.add(pkg.id);
      }
    } catch (_) {
      // A missing or damaged bundled catalog leaves Priota's own skins.
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final raw
          in prefs.getStringList(_installedKey) ?? const <String>[]) {
        try {
          final c = CatalogSkin.fromPackage(raw);
          _installed[c.id] = c;
        } on FormatException {
          // A damaged entry must not hide the others.
        }
      }
      final selected = prefs.getString(_selectionKey);
      _skin =
          available.where((s) => s.id == selected).firstOrNull ?? Skins.classic;
    } catch (_) {
      _skin = Skins.classic;
    }
    notifyListeners();
  }

  Future<void> select(Skin s) async {
    if (s == _skin) return;
    _skin = s;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_selectionKey, s.id);
    } catch (_) {
      // Chosen for this run; saved next time.
    }
  }

  /// The catalog's entries (remote when configured, else the bundled one).
  Future<List<CatalogSkin>> fetchCatalog() async {
    final uri = _catalogUri;
    if (uri == null) {
      return parseCatalog(await _bundle.loadString('${_bundled}catalog.json'));
    }
    return parseCatalog(await _get(uri));
  }

  /// Downloads [entry]'s package, checks it is what the catalog showed, and
  /// keeps it on this device.
  Future<void> install(CatalogSkin entry) async {
    if (isInstalled(entry)) return;
    final uri = _catalogUri;
    final raw = uri == null
        ? await _bundle.loadString('$_bundled${entry.id}.json')
        : await _get(uri.resolve('${entry.id}.json'));
    final pkg = CatalogSkin.fromPackage(raw);
    if (!entry.matches(pkg)) {
      throw const FormatException(
        'Skinnet stemmer ikke med katalogets forhåndsvisning.',
      );
    }
    _installed[pkg.id] = pkg;
    await _persist();
    notifyListeners();
  }

  Future<void> remove(Skin s) async {
    if (!canRemove(s)) return;
    _installed.remove(s.id);
    if (_skin.id == s.id) _skin = Skins.classic;
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_installedKey, [
        for (final c in _installed.values)
          if (!_bundledIds.contains(c.id)) c.packageJson,
      ]);
      await prefs.setString(_selectionKey, _skin.id);
    } catch (_) {}
  }

  Future<String> _get(Uri uri) async {
    final client = _client ?? http.Client();
    try {
      final res = await client.get(uri).timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        throw FormatException('HTTP ${res.statusCode}');
      }
      if (res.bodyBytes.length > 128 * 1024) {
        throw const FormatException('Temafilen er for stor.');
      }
      return const Utf8Decoder().convert(res.bodyBytes);
    } finally {
      if (_client == null) client.close();
    }
  }

  static Uri? _configuredCatalog() {
    const configured = String.fromEnvironment('PRIOTA_SKIN_CATALOG_URL');
    if (configured.isEmpty) return null;
    final uri = Uri.tryParse(configured);
    return uri != null &&
            (uri.scheme == 'https' || uri.scheme == 'http') &&
            uri.host.isNotEmpty
        ? uri
        : null;
  }
}

/// Makes the [SkinController] available to the settings page and the shell.
class SkinScope extends InheritedNotifier<SkinController> {
  const SkinScope({
    super.key,
    required SkinController controller,
    required super.child,
  }) : super(notifier: controller);

  static SkinController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkinScope>()!.notifier!;

  static SkinController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SkinScope>()?.notifier;

  static SkinController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SkinScope>()!.notifier!;
}
