import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A short burst of crystal confetti. Change [burst] to fire it again.
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.burst});

  final int burst;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  List<_Piece> _pieces = const [];

  @override
  void didUpdateWidget(Confetti oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burst != oldWidget.burst && widget.burst > 0) {
      final random = Random();
      _pieces = List.generate(40, (_) => _Piece.random(random));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(
            _controller.isAnimating ? _pieces : const [],
            _controller.value,
          ),
        ),
      ),
    );
  }
}

class _Piece {
  _Piece(this.angle, this.speed, this.color, this.size);

  factory _Piece.random(Random r) => _Piece(
    -pi / 2 + (r.nextDouble() - 0.5) * pi * 1.2,
    250 + r.nextDouble() * 350,
    HSVColor.fromAHSV(1, r.nextDouble() * 360, 0.6, 1).toColor(),
    5 + r.nextDouble() * 7,
  );

  final double angle;
  final double speed;
  final Color color;
  final double size;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.t);

  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.55);
    for (final p in pieces) {
      final d = p.speed * t;
      final pos =
          origin + Offset(cos(p.angle) * d, sin(p.angle) * d + 400 * t * t);
      final paint = Paint()..color = p.color.withValues(alpha: 1 - t);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(t * 8 + p.angle);
      // A tiny diamond-shaped crystal.
      canvas.drawPath(
        Path()
          ..moveTo(0, -p.size)
          ..lineTo(p.size * 0.6, 0)
          ..lineTo(0, p.size)
          ..lineTo(-p.size * 0.6, 0)
          ..close(),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => true;
}
