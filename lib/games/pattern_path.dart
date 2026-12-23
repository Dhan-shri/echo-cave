import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/bouncy.dart';
import 'game_base.dart';

/// Pattern Path: crystals light the path through the cave in a pattern.
/// Which crystal comes next?
class PatternPathGame extends StatefulWidget {
  const PatternPathGame({super.key});

  @override
  State<PatternPathGame> createState() => _PatternPathGameState();
}

class _PatternPathGameState extends GameState<PatternPathGame> {
  late PatternRound _round;
  final Map<String, int> _shake = {};
  String? _placed;

  @override
  Chamber get chamber => Chamber.patterns;

  @override
  String get prompt => _round.numbers
      ? 'What number comes next?'
      : 'What comes next on the path?';

  @override
  List<String> get debugAnswer => [_round.answer];

  @override
  void startRound() {
    _round = makePatternRound(level, round, random);
    _shake.clear();
    _placed = null;
  }

  void _pick(String item) {
    if (busy) return;
    if (item == _round.answer) {
      setState(() => _placed = item);
      if (_round.numbers) praiseWords = 'Next comes $item!';
      correct();
    } else {
      setState(() => _shake[item] = (_shake[item] ?? 0) + 1);
      wrong();
    }
  }

  @override
  Widget buildPlay(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 14,
              children: [
                for (final item in _round.shown)
                  _Stone(
                    child: Text(
                      item,
                      style: _round.numbers
                          ? const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                            )
                          : null,
                    ),
                  ),
                _Stone(
                  key: const ValueKey('next-stone'),
                  glow: chamber.color,
                  child: Text(_placed ?? '❓'),
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final item in _round.options)
              Bouncy(
                key: ValueKey('option-$item'),
                color: Colors.white,
                shake: _shake[item] ?? 0,
                onTap: () => _pick(item),
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: _round.numbers ? 40 : 52,
                    fontWeight: FontWeight.w900,
                    color: _round.numbers ? chamber.color : null,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _Stone extends StatelessWidget {
  const _Stone({super.key, required this.child, this.glow});

  final Widget child;
  final Color? glow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black26,
        shape: BoxShape.circle,
        border: glow == null ? null : Border.all(color: glow!, width: 4),
        boxShadow: glow == null
            ? null
            : [BoxShadow(color: glow!, blurRadius: 18, spreadRadius: 2)],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 34),
        child: child,
      ),
    );
  }
}
