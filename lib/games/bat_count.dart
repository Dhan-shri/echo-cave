import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/bouncy.dart';
import '../widgets/goonj.dart';
import 'game_base.dart';

/// Bat Count: Goonj's friends are hanging in the cave. Tap each bat to count
/// it out loud, then pick how many there are.
class BatCountGame extends StatefulWidget {
  const BatCountGame({super.key});

  @override
  State<BatCountGame> createState() => _BatCountGameState();
}

class _BatCountGameState extends GameState<BatCountGame> {
  late CountRound _round;
  final Set<int> _counted = {};
  final Map<int, int> _shake = {};

  @override
  Chamber get chamber => Chamber.bats;

  @override
  String get prompt => 'How many bats? Tap each one to count!';

  @override
  void startRound() {
    _round = makeCountRound(round, random);
    _counted.clear();
    _shake.clear();
  }

  void _tapBat(int index) {
    if (busy || _counted.contains(index)) return;
    setState(() => _counted.add(index));
    say('${_counted.length}!');
  }

  void _pick(int number) {
    if (busy) return;
    if (number == _round.count) {
      praiseWords = _round.count == 1
          ? 'There is 1 bat!'
          : 'There are ${_round.count} bats!';
      correct();
    } else {
      setState(() => _shake[number] = (_shake[number] ?? 0) + 1);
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
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _round.count; i++)
                  GestureDetector(
                    key: ValueKey('bat-$i'),
                    onTap: () => _tapBat(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _counted.contains(i)
                            ? chamber.color.withValues(alpha: 0.45)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Goonj(size: 44),
                          SizedBox(
                            height: 22,
                            child: _counted.contains(i)
                                ? Text(
                                    '${_counted.toList().indexOf(i) + 1}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final n in _round.options)
              Bouncy(
                key: ValueKey('option-$n'),
                semanticLabel: '$n',
                color: chamber.color,
                shake: _shake[n] ?? 0,
                onTap: () => _pick(n),
                child: Text(
                  '$n',
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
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
