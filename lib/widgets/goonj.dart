import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../state/progress.dart';

/// Goonj, the friendly bat who lives in Echo Cave.
///
/// "Goonj" means "echo" in Hindi. Goonj guides the child through every game,
/// flaps when happy and gives hints in a speech bubble.
class Goonj extends StatefulWidget {
  const Goonj({super.key, this.size = 96, this.happy = false, this.hat});

  final double size;

  /// An outfit emoji drawn on Goonj's head. When null, Goonj wears the
  /// outfit the child picked, if any.
  final String? hat;

  /// Flaps faster and smiles wider when the child gets something right.
  final bool happy;

  @override
  State<Goonj> createState() => _GoonjState();
}

class _GoonjState extends State<Goonj> with SingleTickerProviderStateMixin {
  late final AnimationController _flap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void didUpdateWidget(Goonj oldWidget) {
    super.didUpdateWidget(oldWidget);
    _flap.duration = Duration(milliseconds: widget.happy ? 250 : 900);
    _flap.repeat(reverse: true);
  }

  @override
  void dispose() {
    _flap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Goonj the bat',
      child: AnimatedBuilder(
        animation: _flap,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_flap.value);
          final hat = widget.hat ?? _wornHat(context);
          final body = CustomPaint(
            size: Size(widget.size * 1.6, widget.size),
            painter: _GoonjPainter(flap: t, happy: widget.happy),
          );
          return Transform.translate(
            offset: Offset(0, -6 * t),
            child: hat.isEmpty
                ? body
                : Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      body,
                      Positioned(
                        top: -widget.size * 0.12,
                        child: Text(
                          hat,
                          style: TextStyle(fontSize: widget.size * 0.34),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

String _wornHat(BuildContext context) {
  final scope = context.getInheritedWidgetOfExactType<ProgressScope>();
  return scope?.notifier?.outfit.emoji ?? '';
}

class _GoonjPainter extends CustomPainter {
  _GoonjPainter({required this.flap, required this.happy});

  final double flap;
  final bool happy;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.55);
    final r = size.height * 0.32;
    final body = Paint()..color = const Color(0xFF9575CD);
    final wing = Paint()..color = const Color(0xFF7E57C2);
    final belly = Paint()..color = const Color(0xFFD1C4E9);

    // Wings, which flap by tilting up and down.
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(c.dx + side * r * 0.7, c.dy);
      canvas.rotate(side * (-0.35 + 0.6 * flap));
      final w = r * 2.1;
      final path = Path()
        ..moveTo(0, -r * 0.5)
        ..quadraticBezierTo(side * w * 0.6, -r * 1.3, side * w, -r * 0.4)
        ..quadraticBezierTo(side * w * 0.8, -r * 0.05, side * w * 0.66, r * 0.2)
        ..quadraticBezierTo(side * w * 0.5, -r * 0.1, side * w * 0.33, r * 0.3)
        ..quadraticBezierTo(side * w * 0.2, 0, 0, r * 0.4)
        ..close();
      canvas.drawPath(path, wing);
      canvas.restore();
    }

    // Ears.
    for (final side in [-1.0, 1.0]) {
      final ear = Path()
        ..moveTo(c.dx + side * r * 0.2, c.dy - r * 0.8)
        ..lineTo(c.dx + side * r * 0.75, c.dy - r * 1.45)
        ..lineTo(c.dx + side * r * 0.8, c.dy - r * 0.45)
        ..close();
      canvas.drawPath(ear, body);
    }

    canvas.drawCircle(c, r, body);
    canvas.drawOval(
      Rect.fromCenter(
        center: c.translate(0, r * 0.35),
        width: r * 1.1,
        height: r * 0.9,
      ),
      belly,
    );

    // Eyes.
    final white = Paint()..color = Colors.white;
    final pupil = Paint()..color = const Color(0xFF1A1033);
    for (final side in [-1.0, 1.0]) {
      final eye = c.translate(side * r * 0.38, -r * 0.2);
      canvas.drawCircle(eye, r * 0.28, white);
      canvas.drawCircle(eye.translate(0, r * 0.04), r * 0.15, pupil);
      canvas.drawCircle(eye.translate(r * 0.05, -r * 0.04), r * 0.05, white);
    }

    // Cheeks and smile.
    final cheek = Paint()..color = const Color(0x66FF80AB);
    canvas.drawCircle(c.translate(-r * 0.62, r * 0.18), r * 0.12, cheek);
    canvas.drawCircle(c.translate(r * 0.62, r * 0.18), r * 0.12, cheek);
    final smile = Paint()
      ..color = pupil.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..strokeCap = StrokeCap.round;
    final sweep = happy ? pi * 0.9 : pi * 0.6;
    canvas.drawArc(
      Rect.fromCenter(
        center: c.translate(0, r * 0.12),
        width: r * 0.5,
        height: r * (happy ? 0.5 : 0.35),
      ),
      (pi - sweep) / 2,
      sweep,
      false,
      smile,
    );

    // Two tiny fangs.
    final fang = Paint()..color = Colors.white;
    for (final side in [-1.0, 1.0]) {
      final x = c.dx + side * r * 0.1;
      final y = c.dy + r * 0.3;
      canvas.drawPath(
        Path()
          ..moveTo(x - r * 0.05, y)
          ..lineTo(x + r * 0.05, y)
          ..lineTo(x, y + r * 0.12)
          ..close(),
        fang,
      );
    }
  }

  @override
  bool shouldRepaint(_GoonjPainter old) =>
      old.flap != flap || old.happy != happy;
}

/// Goonj with a speech bubble, used at the top of every game.
class GoonjSays extends StatelessWidget {
  const GoonjSays({super.key, required this.message, this.happy = false});

  final String message;
  final bool happy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Goonj(size: 64, happy: happy),
        const SizedBox(width: 4),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Container(
              key: ValueKey(message),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF2D1B69),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
