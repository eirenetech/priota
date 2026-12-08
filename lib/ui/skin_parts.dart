// Small skin-aware pieces the feed, posts and groups share (ported from
// Design/lib/design_system.dart and feed.dart). Each leaves Klassisk exactly
// as it was: it returns the plain widget there, or nothing where Klassisk
// had nothing.
//
//   SkinListItem      a list row: divider in Klassisk, its own panel in skins
//   SkinCard          a Card in Klassisk, a panel in skins
//   SkinSectionTitle  "Fra dine grupper" with a control beside it (skins only)
//   SkinSortButton    a sort menu on a small control surface
//   SkinActionButton  the prototype's glass/paper action button
//   SkinPhotoFrame    a picture: rounded in glass, taped paper in paper

import 'package:material_ui/material_ui.dart';

import 'package:priota/theme/skin_widgets.dart';

/// The prototype's section heading style (`sectionStyle`).
TextStyle skinSectionStyle(BuildContext context, {double size = 19}) {
  final skin = context.skin;
  return TextStyle(
    fontFamily: skin.font,
    color: skin.palette.ink,
    fontSize: size,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -.45,
  );
}

/// The prototype's quiet secondary text (`mutedStyle`).
TextStyle skinMutedStyle(BuildContext context, {double size = 13}) =>
    TextStyle(color: context.skinPalette.muted, fontSize: size, height: 1.35);

/// Horizontal room around panels in a list: 16 on phones, more on desktop.
EdgeInsets skinListInset(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 720
    ? const EdgeInsets.symmetric(horizontal: 16)
    : const EdgeInsets.symmetric(horizontal: 20);

/// A reaction chip's fill and outline in glass and paper skins (the
/// prototype's chips: a quiet fill, the skin's line, the accent when it is
/// the reader's own; paper chips are cut square). Null in Klassisk.
({Color color, ShapeBorder shape, Color ink})? skinChipStyle(
  BuildContext context, {
  required bool selected,
}) {
  final skin = context.skin;
  if (skin.isClassic) return null;
  final p = skin.palette;
  final ShapeBorder shape = skin.isPaper
      ? RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: selected ? p.accent : p.line.withValues(alpha: .7),
            width: selected ? 1.6 : 1.2,
          ),
        )
      : StadiumBorder(
          side: BorderSide(
            color: selected ? p.accent : p.line.withValues(alpha: .8),
          ),
        );
  return (
    color: selected ? p.tint : p.soft.withValues(alpha: skin.isPaper ? 1 : .55),
    shape: shape,
    ink: p.ink,
  );
}

/// One row of a list of posts, groups, comments…: in Klassisk the [child]
/// as it was, with a divider under it when [divider] is set; in glass and
/// paper skins the child on its own panel, with a [gap] below.
class SkinListItem extends StatelessWidget {
  const SkinListItem({
    super.key,
    required this.child,
    this.divider = true,
    this.gap = 14,
    this.inset = true,
  });

  final Widget child;
  final bool divider;
  final double gap;

  /// Keep the panel off the list's edges (on by default).
  final bool inset;

  @override
  Widget build(BuildContext context) {
    if (context.skin.isClassic) {
      if (!divider) return child;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [child, const Divider(height: 1)],
      );
    }
    final side = inset ? skinListInset(context) : EdgeInsets.zero;
    return Padding(
      padding: side.copyWith(bottom: gap),
      child: SkinPanel(child: child),
    );
  }
}

/// A [Card] in Klassisk ([margin] as the card's margin, null for the
/// theme's); a panel in glass and paper skins, [skinMargin] around it.
class SkinCard extends StatelessWidget {
  const SkinCard({
    super.key,
    required this.child,
    this.margin,
    this.skinMargin = const EdgeInsets.only(bottom: 16),
    this.clipBehavior,
    this.paperColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry skinMargin;
  final Clip? clipBehavior;
  final Color? paperColor;

  @override
  Widget build(BuildContext context) {
    if (context.skin.isClassic) {
      return Card(margin: margin, clipBehavior: clipBehavior, child: child);
    }
    return SkinPanel(margin: skinMargin, paperColor: paperColor, child: child);
  }
}

/// A section heading of the studio skins with an optional control on the
/// right ("Fra dine grupper" · "Nyeste ⌄"). Nothing in Klassisk.
class SkinSectionTitle extends StatelessWidget {
  const SkinSectionTitle(this.title, {super.key, this.trailing, this.icon});

  final String title;
  final Widget? trailing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    if (context.skin.isClassic) return const SizedBox.shrink();
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 17, color: context.skinPalette.accent),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: skinSectionStyle(context)),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// A sort menu on a small control surface: icon, the current choice and a
/// chevron (the prototype's "Nyeste ⌄").
class SkinSortButton<T> extends StatelessWidget {
  const SkinSortButton({
    super.key,
    required this.value,
    required this.items,
    required this.onSelected,
    required this.tooltip,
    this.icon = Icons.schedule,
  });

  final T value;

  /// The choices and their labels, in menu order.
  final List<(T, String)> items;
  final ValueChanged<T> onSelected;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.skinPalette;
    final label = items
        .firstWhere((i) => i.$1 == value, orElse: () => items.first)
        .$2;
    return PopupMenuButton<T>(
      tooltip: tooltip,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final (v, text) in items)
          PopupMenuItem(value: v, child: Text(text)),
      ],
      child: SkinControlSurface(
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: p.muted),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: skinMutedStyle(context)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 3),
              Icon(Icons.expand_more, size: 17, color: p.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// The prototype's action button ("Nyt opslag", "Se begivenhed"): a glass
/// pill in glass skins, a paper scrap in paper skins, a [FilledButton] in
/// Klassisk.
class SkinActionButton extends StatelessWidget {
  const SkinActionButton({
    super.key,
    required this.onPressed,
    required this.label,
    required this.icon,
    this.iconAfter = false,
    this.featured = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final IconData icon;
  final bool iconAfter;

  /// On a featured card: the light paper.
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    if (skin.isClassic || context.skinSolid) {
      return FilledButton.icon(
        onPressed: onPressed,
        iconAlignment: iconAfter ? IconAlignment.end : IconAlignment.start,
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
    }
    final button = FilledButton.icon(
      onPressed: onPressed,
      iconAlignment: iconAfter ? IconAlignment.end : IconAlignment.start,
      icon: Icon(icon, size: 17),
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: skin.isPaper && !skin.builtIn ? p.onAccent : p.ink,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      label: Text(label),
    );
    if (skin.isPaper) {
      return PaperSurface(
        color: !skin.builtIn
            ? p.action
            : featured
            ? const Color(0xfffff1bb)
            : const Color(0xffffaa83),
        backing: !skin.builtIn
            ? p.line
            : featured
            ? const Color(0xffc28c54)
            : const Color(0xffbb5b50),
        fold: false,
        child: button,
      );
    }
    return GlassSurface(
      radius: 13,
      blur: featured ? 8 : 10,
      tint: skin.builtIn
          ? const Color(0x487e55bc)
          : p.accent.withValues(alpha: .20),
      child: button,
    );
  }
}

/// A post's picture: as it was in Klassisk, with rounder corners in glass
/// skins, and on a taped paper mat in paper skins.
class SkinPhotoFrame extends StatelessWidget {
  const SkinPhotoFrame({super.key, required this.child, this.classicRadius});

  final Widget child;

  /// The corner radius Klassisk used (null: no clipping here).
  final BorderRadius? classicRadius;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    if (skin.isClassic) {
      return classicRadius == null
          ? child
          : ClipRRect(borderRadius: classicRadius!, child: child);
    }
    if (skin.isGlass || context.skinSolid) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(skin.isPaper ? 2 : 12),
        child: child,
      );
    }
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: child,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PaperSurface(
          color: const Color(0xfffffcf0),
          backing: const Color(0xffc7b394),
          fold: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 9),
            child: image,
          ),
        ),
        const Positioned(top: -5, left: 10, child: PaperTape()),
        const Positioned(
          top: -5,
          right: 13,
          child: PaperTape(color: Color(0xffffbb7b), angle: .16),
        ),
      ],
    );
  }
}
