// Small helpers for the pages of area C (messages, notifications, events,
// profile, search, settings, group admin, sign-in, invitations, reports,
// info) in glass and paper skins. In Klassisk every helper gives back what
// the page had before, so Klassisk does not change (docs/dev/SKINS.md).

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:priota/core/util/desktop.dart';
import 'package:priota/theme/skin_widgets.dart';

/// A glass or paper skin (not Klassisk).
bool isStudio(BuildContext context) => !context.skin.isClassic;

/// An app bar's title: Klassisk shows it; the studio skins show the page's
/// [SkinPageHeading] in the body instead.
Widget? barTitle(BuildContext context, Widget title) =>
    context.skin.isClassic ? title : null;

/// The padding of a page's scrolling column: [readablePadding] in Klassisk;
/// in the studio skins the same column with room around the panels.
EdgeInsets pagePadding(
  BuildContext context,
  double width, {
  double vertical = 0,
}) {
  if (context.skin.isClassic) return readablePadding(width, vertical: vertical);
  final narrow = width < kRailBreakpoint;
  final edge = narrow ? 14.0 : 28.0;
  final side = math.max(edge, (width - kReadableWidth) / 2);
  return EdgeInsets.fromLTRB(
    side,
    vertical + (narrow ? 6 : 14),
    side,
    vertical + 24,
  );
}

/// One row of a list as its own panel with a gap (SKINS.md rule 4); just the
/// row in Klassisk. [selected] puts the row on the skin's tint.
class PanelItem extends StatelessWidget {
  const PanelItem({
    super.key,
    required this.child,
    this.gap = 10,
    this.selected = false,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double gap;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    if (skin.isClassic) return child;
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: SkinPanel(
        padding: padding,
        fold: false,
        paperColor: selected && skin.isPaper ? skin.palette.tint : null,
        child: selected && skin.isGlass
            ? ColoredBox(
                color: skin.palette.tint.withValues(alpha: .55),
                child: child,
              )
            : child,
      ),
    );
  }
}

/// Several rows in one panel (a settings section, a form): the rows as they
/// were in Klassisk, or a Material card there with [classic].
class PanelGroup extends StatelessWidget {
  const PanelGroup({
    super.key,
    required this.child,
    this.gap = 14,
    this.padding = EdgeInsets.zero,
    this.classic = ClassicPanel.none,
  });

  final Widget child;
  final double gap;
  final EdgeInsetsGeometry padding;
  final ClassicPanel classic;

  @override
  Widget build(BuildContext context) {
    if (context.skin.isClassic) {
      return classic == ClassicPanel.card
          ? SkinPanel(classic: classic, padding: padding, child: child)
          : child;
    }
    return Padding(
      padding: EdgeInsets.only(bottom: gap),
      child: SkinPanel(padding: padding, child: child),
    );
  }
}

/// A drop-in for a plain `Card(margin:, clipBehavior:, child:)`: exactly
/// that Card in Klassisk, a glass or paper panel (with the same margin
/// around it) in the studio skins.
class PanelCard extends StatelessWidget {
  const PanelCard({
    super.key,
    required this.child,
    this.margin,
    this.clipBehavior,
  });

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    if (context.skin.isClassic) {
      return Card(margin: margin, clipBehavior: clipBehavior, child: child);
    }
    final panel = SkinPanel(child: child);
    // A Card's margin is 4 all round when none is given.
    final m = margin ?? const EdgeInsets.all(4);
    return m == EdgeInsets.zero ? panel : Padding(padding: m, child: panel);
  }
}

/// The padding of a page's list that Klassisk gave as
/// `readablePadding(width, vertical: v).add(symmetric(horizontal: h))`.
EdgeInsetsGeometry listPadding(
  BuildContext context,
  double width, {
  double vertical = 16,
  double horizontal = 16,
}) => context.skin.isClassic
    ? readablePadding(
        width,
        vertical: vertical,
      ).add(EdgeInsets.symmetric(horizontal: horizontal))
    : pagePadding(context, width);

/// A [Divider] in Klassisk; nothing in the studio skins, where rows are
/// separate panels.
class ClassicDivider extends StatelessWidget {
  const ClassicDivider({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) => context.skin.isClassic
      ? Divider(height: height)
      : const SizedBox.shrink();
}
