import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A big, bouncy, child-sized button. It squishes when pressed and wobbles
/// when [shake] changes, which is how the game says "not quite".
class Bouncy extends StatefulWidget {
  const Bouncy({
    super.key,
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    this.size = 96,
    this.shake = 0,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  /// Increase this number to make the button wobble once.
  final int shake;
  final String? semanticLabel;

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> with TickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    lowerBound: 0.88,
    upperBound: 1,
    value: 1,
  );
  late final AnimationController _wobble = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void didUpdateWidget(Bouncy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shake != oldWidget.shake) _wobble.forward(from: 0);
  }

  @override
  void dispose() {
    _press.dispose();
    _wobble.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        onTapDown: (_) => _press.reverse(),
        onTapCancel: () => _press.forward(),
        onTapUp: (_) {
          _press.forward();
          widget.onTap?.call();
        },
        child: AnimatedBuilder(
          animation: Listenable.merge([_press, _wobble]),
          builder: (context, child) {
            final dx = sin(_wobble.value * pi * 6) * 10 * (1 - _wobble.value);
            return Transform.translate(
              offset: Offset(dx, 0),
              child: Transform.scale(scale: _press.value, child: child),
            );
          },
          child: Container(
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(widget.size * 0.28),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: 0.5),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
