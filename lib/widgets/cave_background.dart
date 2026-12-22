import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The cave backdrop: a dark gradient with stalactites and twinkling
/// crystals. [glow] (0 to 1) brightens the cave as the child learns.
class CaveBackground extends StatelessWidget {
  const CaveBackground({
    super.key,
    required this.child,
    this.glow = 0.3,
    this.tint = const Color(0xFF7C4DFF),
  });

  final Widget child;
  final double glow;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final top = Color.lerp(const Color(0xFF0D0620), tint, 0.15 + glow * 0.25)!;
    final bottom = Color.lerp(
      const Color(0xFF1E1145),
      tint,
      0.25 + glow * 0.35,
    )!;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
      ),
      child: CustomPaint(
        painter: _CavePainter(glow: glow),
        child: child,
      ),
    );
  }
}

class _CavePainter extends CustomPainter {
  _CavePainter({required this.glow});

  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final rock = Paint()..color = const Color(0x55000000);
    final random = Random(7); // Same cave every time.

    // Stalactites along the top edge.
    var x = 0.0;
    while (x < size.width) {
      final w = 24 + random.nextDouble() * 40;
      final h = 20 + random.nextDouble() * 60;
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..lineTo(x + w, 0)
          ..lineTo(x + w / 2, h)
          ..close(),
        rock,
      );
      x += w * 0.8;
    }

    // Glowing crystal dots. More appear as the cave lights up.
    final dots = 12 + (glow * 40).round();
    for (var i = 0; i < dots; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        80 + random.nextDouble() * (size.height - 80),
      );
      final hue = random.nextDouble() * 360;
      final color = HSVColor.fromAHSV(0.35 + glow * 0.4, hue, 0.5, 1).toColor();
      canvas.drawCircle(
        p,
        1.5 + random.nextDouble() * 2.5,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      );
    }
  }

  @override
  bool shouldRepaint(_CavePainter old) => old.glow != glow;
}
