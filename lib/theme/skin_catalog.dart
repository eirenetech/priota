// Catalog skins: glass or paper with their own six colours, in the design
// prototype's format (Design/README.md, "Skinkatalog"):
//
//   catalog.json  {"version": 1, "skins": [<entry>, …]}
//   <id>.json     {"version": 1, "skin": <entry>}
//   <entry>       {"id", "name", "description", "material": "glas"|"papir",
//                  "colors": {"canvas", "surface", "text", "accent",
//                             "button", "buttonText"}}
//
// Every colour pair that carries text must reach 4.5:1, or the skin is
// refused.

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import 'package:priota/theme/skin.dart';

class CatalogSkin {
  const CatalogSkin._(this.skin, this._colors, this.packageJson);

  final Skin skin;
  final Map<String, Color> _colors;

  /// The package file as it was read, to store it on the device.
  final String packageJson;

  String get id => skin.id;
  String get name => skin.catalogName!;
  String get description => skin.catalogDescription!;

  /// Same id, texts, material and colours: what was previewed is what is
  /// installed.
  bool matches(CatalogSkin other) =>
      id == other.id &&
      name == other.name &&
      description == other.description &&
      skin.material == other.skin.material &&
      _colors.length == other._colors.length &&
      _colors.entries.every((e) => other._colors[e.key] == e.value);

  /// A catalog list entry (no package text yet).
  static CatalogSkin fromEntry(Object? source) =>
      _fromEntry(source, jsonEncode({'version': 1, 'skin': source}));

  /// A `<id>.json` package.
  static CatalogSkin fromPackage(String raw) =>
      _fromEntry(readEnvelope(raw)['skin'], raw);

  static CatalogSkin _fromEntry(Object? source, String packageJson) {
    if (source is! Map<String, dynamic>) {
      throw const FormatException('Ugyldigt tema.');
    }
    final id = _readString(source['id'], 48);
    if (!RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(id) ||
        Skins.byId(id) != null) {
      throw const FormatException('Ugyldigt tema-id.');
    }
    final base = switch (source['material']) {
      'glas' => Skins.futuristic,
      'papir' => Skins.cartoon,
      _ => throw const FormatException('Ukendt materiale.'),
    };
    final values = source['colors'];
    if (values is! Map<String, dynamic>) {
      throw const FormatException('Temapakken mangler en palet.');
    }
    final colors = {
      for (final key in [
        'canvas',
        'surface',
        'text',
        'accent',
        'button',
        'buttonText',
      ])
        key: _readColor(values[key]),
    };
    final canvas = colors['canvas']!;
    final surface = colors['surface']!;
    final ink = colors['text']!;
    final accent = colors['accent']!;
    final action = colors['button']!;
    final onAccent = colors['buttonText']!;
    if (!readable(ink, canvas) ||
        !readable(ink, surface) ||
        !readable(accent, surface) ||
        !readable(onAccent, action)) {
      throw const FormatException('Temapakken har for lav tekstkontrast.');
    }
    final skin = Skin(
      id: id,
      material: base.material,
      font: base.font,
      heroAsset: base.heroAsset,
      catalogName: _readString(source['name'], 65),
      catalogDescription: _readString(source['description'], 160),
      palette: SkinPalette(
        canvas: canvas,
        rail: Color.lerp(canvas, surface, .55)!,
        surface: surface,
        ink: ink,
        muted: Color.lerp(ink, surface, .21)!,
        line: Color.lerp(surface, accent, .38)!,
        soft: Color.lerp(surface, accent, .13)!,
        accent: accent,
        action: action,
        onAccent: onAccent,
        tint: Color.lerp(surface, accent, .25)!,
        lime: base.isPaper ? accent : base.palette.lime,
      ),
    );
    return CatalogSkin._(skin, colors, packageJson);
  }
}

Map<String, dynamic> readEnvelope(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map<String, dynamic> || decoded['version'] != 1) {
    throw const FormatException('Ukendt version af temafilen.');
  }
  return decoded;
}

/// The entries of a `catalog.json`.
List<CatalogSkin> parseCatalog(String raw) {
  final entries = readEnvelope(raw)['skins'];
  if (entries is! List) throw const FormatException('Ugyldig katalogliste.');
  final skins = entries.map(CatalogSkin.fromEntry).toList(growable: false);
  if (skins.map((s) => s.id).toSet().length != skins.length) {
    throw const FormatException('Dublerede tema-id’er i kataloget.');
  }
  return skins;
}

String _readString(Object? value, int limit) {
  if (value is! String || value.trim().isEmpty || value.length > limit) {
    throw const FormatException('Ugyldig tekst i temafilen.');
  }
  return value.trim();
}

Color _readColor(Object? value) {
  if (value is! String || !RegExp(r'^#[a-fA-F0-9]{6}$').hasMatch(value)) {
    throw const FormatException('Ugyldig farve i temafilen.');
  }
  return Color(0xff000000 | int.parse(value.substring(1), radix: 16));
}

/// WCAG contrast of at least 4.5:1.
bool readable(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return x >= y ? (x + .05) / (y + .05) >= 4.5 : (y + .05) / (x + .05) >= 4.5;
}
