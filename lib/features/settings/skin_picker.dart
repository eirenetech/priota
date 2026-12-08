// Indstillinger → Udseende → Tema: Priota's skins as preview cards, chosen
// on this device and applied at once (Design/lib/appearance.dart). The
// catalog opens from here (skin_catalog_dialog.dart).

import 'package:material_ui/material_ui.dart';

import 'package:priota/features/settings/settings_frame.dart';
import 'package:priota/features/settings/skin_catalog_dialog.dart';
import 'package:priota/l10n/app/skins.dart';
import 'package:priota/theme/skin_controller.dart';
import 'package:priota/theme/skin_theme.dart';
import 'package:priota/theme/skin_widgets.dart';

/// A skin's name and description: Priota's own from lib/l10n/app/skins.dart,
/// a catalog skin's as its catalog wrote them.
(String, String) skinTexts(BuildContext context, Skin skin) {
  final m = SkinsAppMessages.of(context);
  return switch (skin.id) {
    'klassisk' => (m.classicName, m.classicDescription),
    'futuristisk' => (m.futuristicName, m.futuristicDescription),
    'tegneserie' => (m.cartoonName, m.cartoonDescription),
    _ => (skin.catalogName ?? skin.id, skin.catalogDescription ?? ''),
  };
}

/// The "Tema" card: every available skin, the catalog button, and a note
/// when high contrast calms glass and paper down. Nothing without a
/// [SkinScope] (tests that pump the settings alone).
class SkinPickerCard extends StatelessWidget {
  const SkinPickerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final skins = SkinScope.maybeOf(context);
    if (skins == null) return const SizedBox.shrink();
    final m = SkinsAppMessages.of(context);
    final current = context.skin;
    return SettingsCard(
      heading: m.heading,
      intro: m.intro,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: () => showSkinCatalog(context),
            icon: const Icon(Icons.storefront_outlined, size: 18),
            label: Text(m.openCatalog),
          ),
        ),
        const SizedBox(height: 14),
        SkinCardGrid(
          children: [
            for (final skin in skins.available)
              SkinCard(
                skin,
                selected: skin.id == current.id,
                onTap: () => skins.select(skin),
                onRemove: skins.canRemove(skin)
                    ? () => skins.remove(skin)
                    : null,
              ),
          ],
        ),
        if (context.skinSolid) ...[
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.contrast,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(m.highContrastNote)),
            ],
          ),
        ],
      ],
    );
  }
}

/// Two cards a row when there is room, one on a phone.
class SkinCardGrid extends StatelessWidget {
  const SkinCardGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = 12.0;
      final width = constraints.maxWidth >= 420
          ? (constraints.maxWidth - gap) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// A skin in its own colours: its illustration (a sketch for Klassisk),
/// name and description, and a check when it is the one in use. In the
/// catalog [action] says "Forhåndsvis" or "Hentet" instead of the check.
class SkinCard extends StatelessWidget {
  const SkinCard(
    this.skin, {
    super.key,
    required this.onTap,
    this.selected = false,
    this.action,
    this.onRemove,
  });

  final Skin skin;
  final VoidCallback onTap;
  final bool selected;
  final String? action;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final p = skin.palette;
    final (name, description) = skinTexts(context, skin);
    final frame = context.skin.isClassic
        ? Theme.of(context).colorScheme.primary
        : context.skinPalette.accent;
    final hero = skin.heroAsset;
    return Semantics(
      selected: action == null ? selected : null,
      button: true,
      child: Material(
        color: p.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
          side: BorderSide(
            color: selected
                ? frame
                : (context.skin.isClassic
                      ? Theme.of(context).colorScheme.outlineVariant
                      : context.skinPalette.line),
            width: selected ? 2.4 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: AspectRatio(
                  aspectRatio: 2.45,
                  child: hero == null || skin.isClassic
                      ? const ClassicSketch()
                      : Image.asset(
                          hero,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                        ),
                ),
              ),
              if (!skin.builtIn)
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (final color in [p.canvas, p.action, p.accent])
                        Expanded(
                          child: ColoredBox(
                            color: color,
                            child: const SizedBox(height: 5),
                          ),
                        ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: skin.font,
                              color: p.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            description,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: skin.font,
                              color: p.muted,
                              fontSize: 12,
                            ),
                          ),
                          if (action case final label?) ...[
                            const SizedBox(height: 8),
                            Text(
                              label,
                              style: TextStyle(
                                fontFamily: skin.font,
                                color: p.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (onRemove != null)
                      IconButton(
                        tooltip: SkinsAppMessages.of(context).remove,
                        onPressed: onRemove,
                        color: p.muted,
                        icon: const Icon(Icons.delete_outline, size: 20),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        action != null
                            ? Icons.arrow_forward
                            : selected
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: p.accent,
                        size: 21,
                        semanticLabel: action == null && selected
                            ? SkinsAppMessages.of(context).selected
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Klassisk's preview: a little drawing of Priota's plain Material layout
/// (rail, app bar, two cards) in its own colours, at any size.
class ClassicSketch extends StatelessWidget {
  const ClassicSketch({super.key});

  static final _scheme = ColorScheme.fromSeed(seedColor: kClassicSeed);

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ClassicSketchPainter(_scheme),
    child: const SizedBox.expand(),
  );
}

class _ClassicSketchPainter extends CustomPainter {
  const _ClassicSketchPainter(this.cs);

  final ColorScheme cs;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final u = h / 100;
    canvas.drawRect(Offset.zero & size, Paint()..color = cs.surface);

    // The rail with four tabs, the first selected.
    final rail = w * .14;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, rail, h),
      Paint()..color = cs.surfaceContainer,
    );
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rail / 2, 16 * u + i * 19 * u),
            width: rail * .62,
            height: 10 * u,
          ),
          Radius.circular(5 * u),
        ),
        Paint()
          ..color = i == 0
              ? cs.secondaryContainer
              : cs.outlineVariant.withValues(alpha: .55),
      );
    }

    // The app bar: a title and the avatar.
    final left = rail + 12 * u;
    final right = w - 12 * u;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 11 * u, w * .22, 7 * u),
        Radius.circular(3 * u),
      ),
      Paint()..color = cs.onSurface.withValues(alpha: .7),
    );
    canvas.drawCircle(
      Offset(right - 5 * u, 14.5 * u),
      5.5 * u,
      Paint()..color = cs.primary,
    );

    // Two cards with an avatar and two lines each.
    for (final (top, first) in [(27.0, .3), (63.0, .22)]) {
      final card = Rect.fromLTRB(left, top * u, right, (top + 30) * u);
      final shape = RRect.fromRectAndRadius(card, Radius.circular(6 * u));
      canvas.drawRRect(shape, Paint()..color = cs.surfaceContainerLow);
      canvas.drawRRect(
        shape,
        Paint()
          ..color = cs.outlineVariant
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        Offset(card.left + 12 * u, card.center.dy),
        6 * u,
        Paint()..color = cs.primaryContainer,
      );
      final x = card.left + 24 * u;
      final span = card.width - 30 * u;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, card.top + 8 * u, span * first * 1.6, 5 * u),
          Radius.circular(2.5 * u),
        ),
        Paint()..color = cs.onSurfaceVariant.withValues(alpha: .55),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, card.top + 17 * u, span * .85, 5 * u),
          Radius.circular(2.5 * u),
        ),
        Paint()..color = cs.outlineVariant,
      );
    }
  }

  @override
  bool shouldRepaint(_ClassicSketchPainter oldDelegate) => cs != oldDelegate.cs;
}
