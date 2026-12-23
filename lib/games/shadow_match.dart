import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/shape_painter.dart';
import 'game_base.dart';

/// Shadow Match: the cave's lantern throws shadows on the wall. Drag each
/// shape onto the shadow it makes.
class ShadowMatchGame extends StatefulWidget {
  const ShadowMatchGame({super.key});

  @override
  State<ShadowMatchGame> createState() => _ShadowMatchGameState();
}

class _ShadowMatchGameState extends GameState<ShadowMatchGame> {
  late ShadowRound _round;
  final Set<CaveShape> _matched = {};

  @override
  Chamber get chamber => Chamber.shadows;

  @override
  String get prompt => 'Drag each shape to its shadow!';

  @override
  List<String> get debugAnswer => [for (final s in _round.shapes) s.name];

  @override
  void startRound() {
    _round = makeShadowRound(level, round, random);
    _matched.clear();
  }

  /// Called when a shape is dropped on a shadow. Public for tests.
  void drop(CaveShape shape, CaveShape shadow) {
    if (busy) return;
    if (shape != shadow) {
      wrong();
      return;
    }
    setState(() => _matched.add(shape));
    if (_matched.length == _round.shapes.length) {
      correct();
    } else {
      say('Yes! That is the ${shape.name}. Keep going!');
    }
  }

  @override
  Widget buildPlay(BuildContext context) {
    final size = _round.shapes.length > 4
        ? 56.0
        : (_round.shapes.length > 3 ? 64.0 : 80.0);
    final one = _round.oneColour ? chamber.color : null;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Wrap(
              spacing: 18,
              runSpacing: 18,
              alignment: WrapAlignment.center,
              children: [
                for (final shape in _round.shapes)
                  _matched.contains(shape)
                      ? SizedBox.square(dimension: size)
                      : Draggable<CaveShape>(
                          key: ValueKey('shape-${shape.name}'),
                          data: shape,
                          feedback: ShapeView(
                            shape: shape,
                            size: size * 1.2,
                            colour: one,
                          ),
                          childWhenDragging: Opacity(
                            opacity: 0.3,
                            child: ShapeView(
                              shape: shape,
                              size: size,
                              colour: one,
                            ),
                          ),
                          child: ShapeView(
                            shape: shape,
                            size: size,
                            colour: one,
                          ),
                        ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Wrap(
            spacing: 18,
            runSpacing: 18,
            alignment: WrapAlignment.center,
            children: [
              for (final shadow in _round.shadows)
                DragTarget<CaveShape>(
                  key: ValueKey('shadow-${shadow.name}'),
                  onWillAcceptWithDetails: (_) => !_matched.contains(shadow),
                  onAcceptWithDetails: (details) => drop(details.data, shadow),
                  builder: (context, candidates, _) => AnimatedScale(
                    duration: const Duration(milliseconds: 150),
                    scale: candidates.isEmpty ? 1 : 1.12,
                    child: ShapeView(
                      shape: shadow,
                      size: size,
                      colour: one,
                      shadow: !_matched.contains(shadow),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
