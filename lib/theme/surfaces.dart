// Glass and paper, ported from the design prototype (Design/lib/surfaces.dart).

import 'dart:math' as math;
import 'dart:ui' as ui show Image, ImageShader, PictureRecorder;

import 'package:material_ui/material_ui.dart';

import 'package:priota/theme/skin.dart';

/// The desk behind the pages of a glass or paper skin: a dark gradient with
/// coloured lights and a light trail (glass), or a warm squared table (paper).
class SkinDesk extends StatelessWidget {
  const SkinDesk({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(child: CustomPaint(painter: _DeskBackdrop(context.skin))),
      child,
    ],
  );
}

class _DeskBackdrop extends CustomPainter {
  const _DeskBackdrop(this.design);

  static final _glassDesks = Expando<Map<bool, ui.Image>>();

  final Skin design;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    if (design.isPaper) {
      canvas.drawRect(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: design.builtIn
                ? const [Color(0xfffff1d8), Color(0xffe6cfae)]
                : [design.palette.canvas, design.palette.soft],
          ).createShader(area),
      );
      final grid = Paint()
        ..color = const Color(0x23795c48)
        ..strokeWidth = .65;
      for (var x = 12.0; x < size.width; x += 24) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      }
      for (var y = 12.0; y < size.height; y += 24) {
        canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
      }
      return;
    }

    // The glass lights are soft, so a small image can serve every window
    // size in the same orientation. Share it across routes using the skin.
    final portrait = size.height > size.width;
    final images = _glassDesks[design] ??= {};
    final image = images.putIfAbsent(portrait, () {
      final artSize = portrait ? const Size(480, 640) : const Size(640, 480);
      final recorder = ui.PictureRecorder();
      _paintGlassDesk(Canvas(recorder), artSize);
      final picture = recorder.endRecording();
      final image = picture.toImageSync(
        artSize.width.toInt(),
        artSize.height.toInt(),
      );
      picture.dispose();
      return image;
    });
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      area,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  void _paintGlassDesk(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: design.builtIn
              ? const [Color(0xff0c0b21), Color(0xff17102a), Color(0xff100c27)]
              : [
                  design.palette.canvas,
                  design.palette.rail,
                  design.palette.canvas,
                ],
        ).createShader(area),
    );
    final span = math.max(size.width, size.height);
    _light(
      canvas,
      area,
      Offset(size.width * .79, size.height * .25),
      span * .46,
      design.builtIn
          ? const Color(0xff4c35aa)
          : Color.lerp(design.palette.canvas, design.palette.accent, .46)!,
    );
    _light(
      canvas,
      area,
      Offset(size.width * .98, size.height * .57),
      span * .36,
      design.builtIn
          ? const Color(0xff175d92)
          : Color.lerp(design.palette.canvas, design.palette.accent, .21)!,
    );
    _light(
      canvas,
      area,
      Offset(size.width * .29, size.height * .71),
      span * .34,
      design.builtIn ? const Color(0xff592661) : design.palette.soft,
    );
    final curve = Path()
      ..moveTo(-54, size.height * .48)
      ..cubicTo(
        size.width * .38,
        -size.height * .07,
        size.width * .63,
        size.height * .88,
        size.width + 54,
        size.height * .34,
      );
    final trail = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
      ..shader = const LinearGradient(
        colors: [
          Color(0x00916eff),
          Color(0x7061dcff),
          Color(0x8cccc3ff),
          Color(0x00916eff),
        ],
      ).createShader(area);
    canvas.drawPath(curve, trail);
    trail
      ..strokeWidth = .8
      ..maskFilter = null;
    canvas.drawPath(curve, trail);
  }

  void _light(
    Canvas canvas,
    Rect area,
    Offset center,
    double radius,
    Color color,
  ) {
    canvas.drawRect(
      area,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_DeskBackdrop oldDelegate) => design != oldDelegate.design;
}

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 20,
    this.tint = const Color(0x821f1737),
    this.rim = true,
  });

  final Widget child;
  final double radius;
  final Color tint;
  final bool rim;

  @override
  Widget build(BuildContext context) {
    // The desk already has soft lights. Tint them directly so every panel
    // can scroll without sampling and blurring the pixels behind it.
    final glass = CustomPaint(
      foregroundPainter: rim ? _GlassRim(radius) : null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.alphaBlend(const Color(0x24ecdfff), tint),
              Color.alphaBlend(const Color(0x07aac7ff), tint),
              Color.alphaBlend(const Color(0x1870a7f3), tint),
            ],
            stops: const [0, .54, 1],
          ),
        ),
        child: child,
      ),
    );
    return radius == 0
        ? glass
        : ClipRRect(borderRadius: BorderRadius.circular(radius), child: glass);
  }
}

class _GlassRim extends CustomPainter {
  const _GlassRim(this.radius);

  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      area.deflate(.65),
      Radius.circular(radius),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xd0e9ddff), Color(0x386fbaf7), Color(0x987ab9fc)],
          stops: [0, .58, 1],
        ).createShader(area),
    );
  }

  @override
  bool shouldRepaint(_GlassRim oldDelegate) => radius != oldDelegate.radius;
}

class PaperSurface extends StatelessWidget {
  const PaperSurface({
    super.key,
    required this.child,
    this.color = const Color(0xfffff7e5),
    this.backing = const Color(0xffdecba9),
    this.layers = true,
    this.fold = true,
  });

  final Widget child;
  final Color color;
  final Color backing;
  final bool layers;
  final bool fold;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PaperLayers(color, backing, layers),
    foregroundPainter: fold ? const _PaperFold() : null,
    child: ClipPath(
      clipper: const _PaperClipper(),
      child: Material(type: MaterialType.transparency, child: child),
    ),
  );
}

class _PaperLayers extends CustomPainter {
  const _PaperLayers(this.color, this.backing, this.layers);

  final Color color;
  final Color backing;
  final bool layers;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final edge = _paperEdge(size);
    if (layers) {
      canvas.drawShadow(
        edge.shift(const Offset(2, 4)),
        const Color(0xff503321),
        7,
        false,
      );
      canvas.drawPath(edge.shift(const Offset(4, 5)), Paint()..color = backing);
    }
    canvas.drawPath(
      edge,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, const Color(0xffdabd93), .26)!],
        ).createShader(area),
    );

    canvas.drawPath(edge, _paperGrain);

    canvas.drawPath(
      edge,
      Paint()
        ..color = const Color(0x997d6047)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85,
    );
  }

  @override
  bool shouldRepaint(_PaperLayers oldDelegate) =>
      color != oldDelegate.color ||
      backing != oldDelegate.backing ||
      layers != oldDelegate.layers;
}

/// A repeat of the fleck pattern, shared by every paper panel. Rasterize the
/// small tile at 2× so the fine dots keep their edges on high-DPI displays.
final Paint _paperGrain = _buildPaperGrain();

Paint _buildPaperGrain() {
  const width = 56;
  const height = 7;
  const scale = 2;
  const y = 3.0;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale.toDouble());
  final fleck = Paint()..color = const Color(0x1c835033);
  for (var x = 3.0; x < width; x += 8) {
    final drift = (x * 3 + y * 13) % 7;
    canvas.drawCircle(
      Offset(x + drift, y + drift * .45),
      drift < 2 ? .52 : .28,
      fleck,
    );
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width * scale, height * scale);
  picture.dispose();
  return Paint()
    ..shader = ui.ImageShader(
      image,
      TileMode.repeated,
      TileMode.repeated,
      Matrix4.diagonal3Values(1 / scale, 1 / scale, 1).storage,
      filterQuality: FilterQuality.low,
    );
}

class _PaperFold extends CustomPainter {
  const _PaperFold();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 48) return;
    final corner = Path()
      ..moveTo(size.width - 14, 1.4)
      ..lineTo(size.width - 13, 14)
      ..lineTo(size.width - 1, 13)
      ..close();
    canvas.drawShadow(corner, const Color(0xff806344), 1.5, true);
    canvas.drawPath(corner, Paint()..color = const Color(0x81d0af81));
  }

  @override
  bool shouldRepaint(_PaperFold oldDelegate) => false;
}

class _PaperClipper extends CustomClipper<Path> {
  const _PaperClipper();

  @override
  Path getClip(Size size) => _paperEdge(size);

  @override
  bool shouldReclip(_PaperClipper oldClipper) => false;
}

Path _paperEdge(Size size) {
  final width = size.width;
  final height = size.height;
  final teeth = math.max(3, (width / 21).round());
  final path = Path()
    ..moveTo(1, 2.5)
    ..lineTo(width * .32, .8)
    ..lineTo(width * .61, 2)
    ..lineTo(width - 14, 1.4)
    ..lineTo(width - 1, 13)
    ..lineTo(width - 2.3, height * .63)
    ..lineTo(width - 1, height - 4.1);
  for (var index = teeth - 1; index > 0; index--) {
    final x = width * index / teeth;
    path
      ..lineTo(x + 2.4, height - 1.4 - (index * 5 % 3))
      ..lineTo(x, height - 3.3 - (index % 2));
  }
  return path
    ..lineTo(2.7, height - 2.3)
    ..lineTo(1, height * .44)
    ..close();
}

class PaperTape extends StatelessWidget {
  const PaperTape({
    super.key,
    this.angle = -.12,
    this.color = const Color(0xff91baad),
  });

  final double angle;
  final Color color;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Transform.rotate(
        angle: angle,
        child: SizedBox(
          width: 61,
          height: 18,
          child: CustomPaint(painter: _TapePaint(color)),
        ),
      ),
    ),
  );
}

class _TapePaint extends CustomPainter {
  const _TapePaint(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..moveTo(2, 0)
      ..lineTo(size.width - 1, 1)
      ..lineTo(size.width - 3, 5)
      ..lineTo(size.width, 9)
      ..lineTo(size.width - 3, 13)
      ..lineTo(size.width - 1, size.height)
      ..lineTo(1, size.height - 1)
      ..lineTo(3, 13)
      ..lineTo(0, 9)
      ..lineTo(3, 6)
      ..close();
    canvas.drawShadow(edge, const Color(0xaa493825), 2, true);
    canvas.drawPath(edge, Paint()..color = color.withValues(alpha: .82));
    canvas.save();
    canvas.clipPath(edge);
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: .32)
      ..strokeWidth = 2;
    for (var x = -12.0; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, size.height), Offset(x + 12, 0), stripe);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TapePaint oldDelegate) => color != oldDelegate.color;
}
