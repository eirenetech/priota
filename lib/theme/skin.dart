// Priota's skins: Klassisk (the plain Material app), Futuristisk (glass) and
// Tegneserie (cut paper), plus catalog skins (glass or paper with their own
// colours). Ported from the design prototype (Design/lib/style.dart).
//
// The skin is chosen on this device (SkinController); Theta's account only
// knows light, dark and system, which Klassisk keeps following.

import 'package:material_ui/material_ui.dart';

/// What a skin's panels are made of.
enum SkinMaterial {
  /// Klassisk: Material cards and colours, as Priota always looked.
  plain,

  /// Translucent glass with lit rims and a softly lit backdrop.
  glass,

  /// Cut paper with torn edges, fibres, folds and tape.
  paper,
}

/// The twelve colour roles of the prototype's palette.
@immutable
class SkinPalette {
  const SkinPalette({
    required this.canvas,
    required this.rail,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.soft,
    required this.accent,
    required this.action,
    required this.onAccent,
    required this.tint,
    required this.lime,
  });

  /// The desk behind everything.
  final Color canvas;

  /// The side menu and input fields.
  final Color rail;

  /// Panels and dialogs.
  final Color surface;

  /// Text.
  final Color ink;

  /// Secondary text.
  final Color muted;

  /// Borders and dividers.
  final Color line;

  /// Quiet fills (chips, selected rows).
  final Color soft;

  /// Links, icons, the selected tab.
  final Color accent;

  /// Primary buttons.
  final Color action;

  /// Text on [action].
  final Color onAccent;

  /// Highlighted backgrounds (date chips, the active tab).
  final Color tint;

  /// A second highlight (badges, "new").
  final Color lime;

  @override
  bool operator ==(Object other) =>
      other is SkinPalette &&
      other.canvas == canvas &&
      other.rail == rail &&
      other.surface == surface &&
      other.ink == ink &&
      other.muted == muted &&
      other.line == line &&
      other.soft == soft &&
      other.accent == accent &&
      other.action == action &&
      other.onAccent == onAccent &&
      other.tint == tint &&
      other.lime == lime;

  @override
  int get hashCode => Object.hash(
    canvas,
    rail,
    surface,
    ink,
    muted,
    line,
    soft,
    accent,
    action,
    onAccent,
    tint,
    lime,
  );
}

@immutable
class Skin {
  const Skin({
    required this.id,
    required this.material,
    required this.palette,
    this.font,
    this.heroAsset,
    this.builtIn = false,
    this.catalogName,
    this.catalogDescription,
  });

  /// `klassisk`, `futuristisk`, `tegneserie`, or a catalog skin's id.
  final String id;
  final SkinMaterial material;
  final SkinPalette palette;

  /// The font family (registered in pubspec.yaml), or null for the default.
  final String? font;

  /// The illustration for featured cards and the skin's preview.
  final String? heroAsset;

  /// One of Priota's own skins (their exact prototype colours and paper
  /// tones); catalog skins derive those from their palette.
  final bool builtIn;

  /// A catalog skin's name and description, as the catalog wrote them (the
  /// built-in skins' names are in lib/l10n/app/skins.dart).
  final String? catalogName;
  final String? catalogDescription;

  bool get isClassic => material == SkinMaterial.plain;
  bool get isGlass => material == SkinMaterial.glass;
  bool get isPaper => material == SkinMaterial.paper;

  /// Glass is dark, paper is light; Klassisk follows the account.
  Brightness? get fixedBrightness => switch (material) {
    SkinMaterial.plain => null,
    SkinMaterial.glass => Brightness.dark,
    SkinMaterial.paper => Brightness.light,
  };

  @override
  bool operator ==(Object other) =>
      other is Skin &&
      other.id == id &&
      other.material == material &&
      other.palette == palette &&
      other.font == font;

  @override
  int get hashCode => Object.hash(id, material, palette, font);
}

/// Priota's own skins.
abstract final class Skins {
  static const classic = Skin(
    id: 'klassisk',
    material: SkinMaterial.plain,
    builtIn: true,
    // Only the brand mark and previews read it; the app itself keeps the
    // Material colours seeded from Priota's blue.
    palette: SkinPalette(
      canvas: Color(0xfff7f9fc),
      rail: Color(0xffeef2f8),
      surface: Color(0xffffffff),
      ink: Color(0xff1a1c1e),
      muted: Color(0xff43474e),
      line: Color(0xffc3c6cf),
      soft: Color(0xffe1e2e8),
      accent: Color(0xff3d5a80),
      action: Color(0xff3d5a80),
      onAccent: Color(0xffffffff),
      tint: Color(0xffd4e3ff),
      lime: Color(0xff98cbff),
    ),
  );

  static const futuristic = Skin(
    id: 'futuristisk',
    material: SkinMaterial.glass,
    builtIn: true,
    font: 'Manrope',
    heroAsset: 'assets/skins/futuristisk.jpg',
    palette: SkinPalette(
      canvas: Color(0xff12101d),
      rail: Color(0xff181522),
      surface: Color(0xff211b30),
      ink: Color(0xfffaf4ff),
      muted: Color(0xffcdc0dd),
      line: Color(0xff49385c),
      soft: Color(0xff302640),
      accent: Color(0xffd0b4ff),
      action: Color(0xffd0b4ff),
      onAccent: Color(0xff211332),
      tint: Color(0xff3d2c54),
      lime: Color(0xffddf7a8),
    ),
  );

  static const cartoon = Skin(
    id: 'tegneserie',
    material: SkinMaterial.paper,
    builtIn: true,
    font: 'Bricolage',
    heroAsset: 'assets/skins/tegneserie.jpg',
    palette: SkinPalette(
      canvas: Color(0xfff8efdc),
      rail: Color(0xfffff5db),
      surface: Color(0xfffffaeb),
      ink: Color(0xff261d2a),
      muted: Color(0xff60515c),
      line: Color(0xff3a2a3b),
      soft: Color(0xfff2e5c4),
      accent: Color(0xffa9362d),
      action: Color(0xfffb795d),
      onAccent: Color(0xff291b28),
      tint: Color(0xffffdd79),
      lime: Color(0xff285447),
    ),
  );

  static const builtIns = [classic, futuristic, cartoon];

  static Skin? byId(String? id) {
    for (final s in builtIns) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// A theme extension so any widget can ask which skin is active, also in
/// tests that build a plain MaterialApp (they get Klassisk).
class ActiveSkin extends ThemeExtension<ActiveSkin> {
  const ActiveSkin(this.skin);

  final Skin skin;

  @override
  ActiveSkin copyWith({Skin? skin}) => ActiveSkin(skin ?? this.skin);

  @override
  ActiveSkin lerp(ActiveSkin? other, double t) =>
      other == null || t < .5 ? this : other;
}

extension SkinContext on BuildContext {
  Skin get skin =>
      Theme.of(this).extension<ActiveSkin>()?.skin ?? Skins.classic;

  SkinPalette get skinPalette => skin.palette;

  /// Glass and paper without their textures: the account's or the system's
  /// high contrast asks for solid, plainly readable panels.
  bool get skinSolid => MediaQuery.maybeHighContrastOf(this) ?? false;
}
