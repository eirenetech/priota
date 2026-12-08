// Skin-aware building blocks. In Klassisk each looks exactly as Priota did
// before (or adds nothing); in glass and paper skins they are the
// prototype's panels, controls, headings and brand (Design/lib/design_system.dart).
//
//   SkinPanel(child: …)          a card: nothing extra / Card / glass / paper
//   SkinPageHeading('Dit feed')  the big page title (studio skins only)
//   PriotaBrand()                the logo mark and wordmark
//   SkinHero(…)                  a featured card with the skin's illustration
//   SkinDateChip(day:, month:)   the date block of an event row

import 'package:material_ui/material_ui.dart';

import 'package:priota/l10n/app/skins.dart';
import 'package:priota/theme/skin.dart';
import 'package:priota/theme/surfaces.dart';

export 'package:priota/theme/skin.dart';
export 'package:priota/theme/surfaces.dart'
    show GlassSurface, PaperSurface, PaperTape, SkinDesk;

/// How a [SkinPanel] looks in Klassisk.
enum ClassicPanel {
  /// Just the child (with the padding): where Klassisk had no card.
  none,

  /// A Material [Card], where Klassisk had one.
  card,
}

/// A raised panel: glass in glass skins, a paper cut-out in paper skins.
class SkinPanel extends StatelessWidget {
  const SkinPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.classic = ClassicPanel.none,
    this.margin = EdgeInsets.zero,
    this.radius,
    this.paperColor,
    this.fold = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final ClassicPanel classic;

  /// Glass corner radius (default 20).
  final double? radius;

  /// A paper colour other than the skin's surface (a note, a highlight).
  final Color? paperColor;

  /// The folded corner of paper panels.
  final bool fold;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final inner = Padding(padding: padding, child: child);
    Widget panel;
    if (skin.isClassic) {
      panel = classic == ClassicPanel.card
          ? Card(margin: EdgeInsets.zero, child: inner)
          : inner;
    } else if (context.skinSolid) {
      final p = skin.palette;
      panel = DecoratedBox(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(
            skin.isPaper ? 4 : (radius ?? 20),
          ),
          border: Border.all(color: p.ink, width: 1.4),
        ),
        child: Material(type: MaterialType.transparency, child: inner),
      );
    } else if (skin.isPaper) {
      final p = skin.palette;
      panel = PaperSurface(
        color:
            paperColor ??
            (skin.builtIn
                ? const Color(0xfffff7e5)
                : Color.lerp(p.surface, const Color(0xfffff7e5), .18)!),
        backing: skin.builtIn ? const Color(0xffdecba9) : p.line,
        fold: fold,
        child: inner,
      );
    } else {
      panel = GlassSurface(
        radius: radius ?? 20,
        tint: skin.builtIn
            ? const Color(0x821f1737)
            : skin.palette.surface.withValues(alpha: .51),
        child: Material(type: MaterialType.transparency, child: inner),
      );
    }
    return margin == EdgeInsets.zero
        ? panel
        : Padding(padding: margin, child: panel);
  }
}

/// A smaller surface for a control (the search field, a chip row).
class SkinControlSurface extends StatelessWidget {
  const SkinControlSurface({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    if (skin.isClassic || context.skinSolid) return child;
    if (skin.isPaper) {
      return PaperSurface(
        color: const Color(0xfffff1d4),
        layers: false,
        fold: false,
        child: child,
      );
    }
    return GlassSurface(
      radius: 11,
      blur: 7,
      tint: const Color(0x48212a4b),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// The big page title of the studio skins ("Dit feed", "Beskeder"): on a
/// paper label in paper skins. Klassisk shows its titles in the app bar, so
/// this renders nothing there.
class SkinPageHeading extends StatelessWidget {
  const SkinPageHeading(this.title, {super.key, this.subtitle, this.action});

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    if (skin.isClassic) return const SizedBox.shrink();
    final p = skin.palette;
    final narrow = MediaQuery.sizeOf(context).width < 720;
    final heading = Text(
      title,
      style: TextStyle(
        fontFamily: skin.font,
        color: p.ink,
        fontSize: narrow ? 34 : 43,
        height: 1.1,
        fontWeight: FontWeight.w800,
        letterSpacing: narrow ? -1.45 : -2.0,
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 16),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 10,
        spacing: 12,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: skin.isPaper && !context.skinSolid
                    ? PaperSurface(
                        color: skin.builtIn
                            ? const Color(0xffffdf93)
                            : p.action,
                        backing: skin.builtIn
                            ? const Color(0xffdda366)
                            : p.line,
                        fold: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(13, 5, 14, 8),
                          child: heading,
                        ),
                      )
                    : heading,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 7),
                Text(
                  subtitle!,
                  style: TextStyle(color: p.muted, fontSize: 14, height: 1.35),
                ),
              ],
            ],
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Priota's mark (two loops) on the skin's gradient, with the wordmark.
class PriotaBrand extends StatelessWidget {
  const PriotaBrand({
    super.key,
    this.wordmark = true,
    this.subtitle = false,
    this.size = 40,
  });

  final bool wordmark;
  final bool subtitle;
  final double size;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final p = skin.palette;
    final colors = switch (skin.material) {
      SkinMaterial.paper => const [Color(0xffffe193), Color(0xfffb795d)],
      // The app icon's gradient (tool/brand/make_icons.py).
      SkinMaterial.glass => const [Color(0xffe4c8ff), Color(0xff7c4ddb)],
      SkinMaterial.plain => [
        Theme.of(context).colorScheme.primaryContainer,
        Theme.of(context).colorScheme.primary,
      ],
    };
    final markColor = skin.isClassic
        ? Theme.of(context).colorScheme.onPrimary
        : p.onAccent;
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * .3),
        border: skin.isPaper ? Border.all(color: p.line, width: 1.8) : null,
      ),
      child: CustomPaint(painter: _BrandMark(markColor)),
    );
    if (!wordmark) return ExcludeSemantics(child: mark);
    final ink = skin.isClassic
        ? Theme.of(context).colorScheme.onSurface
        : p.ink;
    final muted = skin.isClassic
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : p.muted;
    return Semantics(
      label: 'Priota',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          mark,
          SizedBox(width: size * .25),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'priota',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: skin.font,
                    color: ink,
                    fontSize: size * .7,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.4,
                  ),
                ),
                if (subtitle)
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(
                      SkinsAppMessages.of(context).brandSubtitle,
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandMark extends CustomPainter {
  const _BrandMark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36, size.height / 36);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(18, 19)
      ..cubicTo(16.1, 25.8, 8.6, 25.5, 8.6, 20.2)
      ..cubicTo(8.6, 16, 13.1, 13.7, 18, 17)
      ..cubicTo(19.9, 10.2, 27.4, 10.5, 27.4, 15.8)
      ..cubicTo(27.4, 20, 22.9, 22.3, 18, 19);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BrandMark oldDelegate) => color != oldDelegate.color;
}

/// A featured card with the skin's illustration on the right: a label, a
/// big title, a line and an action (the prototype's "Fremhævet begivenhed").
/// Without an illustration (Klassisk) it is a plain card.
class SkinHero extends StatelessWidget {
  const SkinHero({
    super.key,
    required this.label,
    required this.title,
    this.subtitle,
    this.action,
    this.icon = Icons.event_outlined,
  });

  final String label;
  final String title;
  final String? subtitle;
  final Widget? action;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final theme = Theme.of(context);
    final p = skin.palette;
    final ink = skin.isClassic ? theme.colorScheme.onSurface : p.ink;
    final narrow = MediaQuery.sizeOf(context).width < 720;
    final text = Padding(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: skin.isClassic
                  ? theme.colorScheme.secondaryContainer
                  : p.tint.withValues(alpha: .85),
              borderRadius: BorderRadius.circular(skin.isPaper ? 3 : 8),
              border: Border.all(
                color: skin.isClassic ? Colors.transparent : p.line,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 13,
                  color: skin.isClassic
                      ? theme.colorScheme.onSecondaryContainer
                      : p.ink,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: skin.font,
              color: ink,
              fontSize: narrow ? 30 : 42,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: narrow ? -1.2 : -1.8,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: TextStyle(
                color: ink,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
    final hero = skin.heroAsset;
    if (hero == null || context.skinSolid) {
      return SkinPanel(classic: ClassicPanel.card, child: text);
    }
    final art = ExcludeSemantics(
      child: ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.transparent, Colors.black, Colors.black],
          stops: [0, .32, 1],
        ).createShader(r),
        blendMode: BlendMode.dstIn,
        child: Image.asset(
          hero,
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
        ),
      ),
    );
    return SkinPanel(
      paperColor: skin.isPaper
          ? (skin.builtIn ? const Color(0xffffd056) : p.tint)
          : null,
      // A minimum height, not a fixed one: a long title, a wrapped date or
      // a larger text size grows the card instead of pushing the button out.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: narrow ? 230 : 244,
          minWidth: double.infinity,
        ),
        child: Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned.fill(left: narrow ? 0 : 160, child: art),
            if (narrow)
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        (skin.isPaper ? const Color(0xffffd056) : p.canvas)
                            .withValues(alpha: .92),
                        (skin.isPaper ? const Color(0xffffd056) : p.canvas)
                            .withValues(alpha: .15),
                      ],
                    ),
                  ),
                ),
              ),
            text,
          ],
        ),
      ),
    );
  }
}

/// The date block of an event row: day over a short month.
class SkinDateChip extends StatelessWidget {
  const SkinDateChip({super.key, required this.day, required this.month});

  final String day;
  final String month;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    final theme = Theme.of(context);
    final p = skin.palette;
    final fg = skin.isClassic
        ? theme.colorScheme.onSecondaryContainer
        : p.accent;
    return ExcludeSemantics(
      child: Container(
        width: 47,
        height: 51,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(skin.isPaper ? 4 : 10),
          color: skin.isClassic ? theme.colorScheme.secondaryContainer : p.tint,
          border: Border.all(
            color: skin.isClassic ? Colors.transparent : p.line,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                day,
                style: TextStyle(
                  color: fg,
                  fontSize: 20,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                month.toUpperCase(),
                style: TextStyle(
                  color: fg,
                  fontSize: 9,
                  letterSpacing: 1,
                  height: 1,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
