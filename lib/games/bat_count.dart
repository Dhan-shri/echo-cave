import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/bouncy.dart';
import '../widgets/goonj.dart';
import 'game_base.dart';

/// Bat Count: Goonj's friends hang in the cave. Count them by tapping each
/// one, then (at higher levels) add two groups or work out how many are
/// left after some fly away.
class BatCountGame extends StatefulWidget {
  const BatCountGame({super.key});

  @override
  State<BatCountGame> createState() => _BatCountGameState();
}

class _BatCountGameState extends GameState<BatCountGame> {
  late CountRound _round;
  final List<int> _counted = [];
  final Map<int, int> _shake = {};

  @override
  Chamber get chamber => Chamber.bats;

  @override
  String get prompt => switch (_round.mode) {
    CountMode.count => 'How many bats? Tap each one to count!',
    CountMode.add => 'How many bats altogether?',
    CountMode.takeAway => '${_round.second} flew away! How many are left?',
  };

  @override
  String get spokenPrompt => switch (_round.mode) {
    CountMode.count => prompt,
    CountMode.add =>
      '${_round.first} bats and ${_round.second} more. How many altogether?',
    CountMode.takeAway =>
      '${_round.first} bats. ${_round.second} flew away! How many are left?',
  };

  @override
  List<String> get debugAnswer => ['${_round.answer}'];

  @override
  void startRound() {
    _round = makeCountRound(level, round, random);
    _counted.clear();
    _shake.clear();
  }

  /// Bats the child can tap. In take-away, the ones that flew are faded.
  int get _batsShown => _round.mode == CountMode.add
      ? _round.first + _round.second
      : _round.first;

  bool _flewAway(int i) =>
      _round.mode == CountMode.takeAway && i >= _round.first - _round.second;

  void _tapBat(int index) {
    if (busy || _counted.contains(index) || _flewAway(index)) return;
    setState(() => _counted.add(index));
    say('${_counted.length}!');
  }

  void _pick(int number) {
    if (busy) return;
    if (number == _round.answer) {
      praiseWords = switch (_round.mode) {
        CountMode.add => '${_round.first} and ${_round.second} make $number!',
        CountMode.takeAway => '$number bats are left!',
        CountMode.count =>
          number == 1 ? 'There is 1 bat!' : 'There are $number bats!',
      };
      correct();
    } else {
      setState(() => _shake[number] = (_shake[number] ?? 0) + 1);
      wrong();
    }
  }

  Widget _bat(int i, double size) {
    final counted = _counted.indexOf(i);
    final gone = _flewAway(i);
    return GestureDetector(
      key: ValueKey('bat-$i'),
      onTap: () => _tapBat(i),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 400),
        opacity: gone ? 0.25 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: counted >= 0
                ? chamber.color.withValues(alpha: 0.45)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Goonj(size: size, hat: ''),
              SizedBox(
                height: 20,
                child: Text(
                  gone ? '💨' : (counted >= 0 ? '${counted + 1}' : ''),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget buildPlay(BuildContext context) {
    final total = _batsShown;
    final size = total > 12 ? 30.0 : (total > 6 ? 36.0 : 44.0);
    Widget group(int from, int to) => Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [for (var i = from; i < to; i++) _bat(i, size)],
    );
    final bats = _round.mode == CountMode.add
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              group(0, _round.first),
              Text(
                '+',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: chamber.color,
                ),
              ),
              group(_round.first, total),
            ],
          )
        : group(0, total);
    return Column(
      children: [
        Expanded(
          child: Center(child: SingleChildScrollView(child: bats)),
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
