import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';

const shapeColors = <CaveShape, Color>{
  CaveShape.circle: Color(0xFFFF5252),
  CaveShape.square: Color(0xFF448AFF),
  CaveShape.triangle: Color(0xFFFFD740),
  CaveShape.star: Color(0xFFFFAB40),
  CaveShape.heart: Color(0xFFFF4081),
  CaveShape.hexagon: Color(0xFF69F0AE),
  CaveShape.moon: Color(0xFFE1BEE7),
  CaveShape.diamond: Color(0xFF18FFFF),
};

String shapeName(CaveShape shape) => shape.name;

/// Draws a [CaveShape] in its own colour, or as a dark shadow.
class ShapeView extends StatelessWidget {
  const ShapeView({
    super.key,
    required this.shape,
    this.size = 72,
    this.shadow = false,
    this.colour,
  });

  final CaveShape shape;
  final double size;
  final bool shadow;

  /// Paints every shape in this colour instead of its own.
  final Color? colour;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: shadow ? '${shape.name} shadow' : shape.name,
      child: CustomPaint(
        size: Size.square(size),
        painter: _ShapePainter(
          shape,
          shadow ? const Color(0xCC07030F) : (colour ?? shapeColors[shape]!),
        ),
      ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  _ShapePainter(this.shape, this.color);

  final CaveShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(pathFor(shape, size), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ShapePainter old) =>
      old.shape != shape || old.color != color;
}

Path pathFor(CaveShape shape, Size size) {
  final w = size.width;
  final h = size.height;
  final c = Offset(w / 2, h / 2);
  final r = min(w, h) / 2 * 0.9;
  switch (shape) {
    case CaveShape.circle:
      return Path()..addOval(Rect.fromCircle(center: c, radius: r));
    case CaveShape.square:
      return Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCircle(center: c, radius: r * 0.85),
          Radius.circular(r * 0.15),
        ),
      );
    case CaveShape.triangle:
      return Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r, c.dy + r * 0.8)
        ..lineTo(c.dx - r, c.dy + r * 0.8)
        ..close();
    case CaveShape.star:
      final path = Path();
      for (var i = 0; i < 10; i++) {
        final radius = i.isEven ? r : r * 0.45;
        final a = -pi / 2 + i * pi / 5;
        final p = c + Offset(cos(a) * radius, sin(a) * radius);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    case CaveShape.heart:
      return Path()
        ..moveTo(c.dx, c.dy + r * 0.9)
        ..cubicTo(
          c.dx - r * 1.4,
          c.dy - r * 0.1,
          c.dx - r * 0.7,
          c.dy - r * 1.2,
          c.dx,
          c.dy - r * 0.45,
        )
        ..cubicTo(
          c.dx + r * 0.7,
          c.dy - r * 1.2,
          c.dx + r * 1.4,
          c.dy - r * 0.1,
          c.dx,
          c.dy + r * 0.9,
        )
        ..close();
    case CaveShape.hexagon:
      final path = Path();
      for (var i = 0; i < 6; i++) {
        final a = i * pi / 3;
        final p = c + Offset(cos(a) * r, sin(a) * r);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      return path..close();
    case CaveShape.moon:
      return Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: c, radius: r)),
        Path()..addOval(
          Rect.fromCircle(center: c.translate(r * 0.45, -r * 0.2), radius: r),
        ),
      );
    case CaveShape.diamond:
      return Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r * 0.7, c.dy)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r * 0.7, c.dy)
        ..close();
  }
}
