import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/bouncy.dart';
import 'game_base.dart';

/// Colour Splash: Goonj's paint pots. Hear a colour and tap it, say what
/// colour a thing is, and at higher levels mix two paints.
class ColourSplashGame extends StatefulWidget {
  const ColourSplashGame({super.key});

  @override
  State<ColourSplashGame> createState() => _ColourSplashGameState();
}

class _ColourSplashGameState extends GameState<ColourSplashGame> {
  late ColourRound _round;
  final Map<String, int> _shake = {};
  bool _revealed = false;

  @override
  Chamber get chamber => Chamber.colours;

  @override
  String get prompt => switch (_round.mode) {
    ColourMode.findColour => 'Tap the ${_round.answer} paint!',
    ColourMode.nameThing => 'What colour is the ${_round.thing!.$2}?',
    ColourMode.mix => '${_cap(_round.mix!.$1)} and ${_round.mix!.$2} make…?',
  };

  @override
  String get spokenPrompt => _round.mode == ColourMode.mix
      ? '${_cap(_round.mix!.$1)} and ${_round.mix!.$2} make which colour?'
      : prompt;

  @override
  List<String> get debugAnswer => [_round.answer];

  @override
  void startRound() {
    _round = makeColourRound(level, round, random);
    _shake.clear();
    _revealed = false;
  }

  void _pick(String name) {
    if (busy) return;
    if (name == _round.answer) {
      setState(() => _revealed = true);
      praiseWords = switch (_round.mode) {
        ColourMode.findColour => 'That is $name!',
        ColourMode.nameThing => 'The ${_round.thing!.$2} is $name!',
        ColourMode.mix =>
          '${_cap(_round.mix!.$1)} and ${_round.mix!.$2} make $name!',
      };
      correct();
    } else {
      setState(() => _shake[name] = (_shake[name] ?? 0) + 1);
      wrong();
    }
  }

  @override
  Widget buildPlay(BuildContext context) {
    final answer = _round.answer;
    final Widget show = switch (_round.mode) {
      ColourMode.findColour => Text(
        _revealed ? answer : '🎨',
        style: TextStyle(
          fontSize: _revealed ? 56 : 110,
          fontWeight: FontWeight.w900,
          color: Color(colourArgb(answer)),
        ),
      ),
      ColourMode.nameThing => Text(
        _round.thing!.$1,
        style: const TextStyle(fontSize: 120),
      ),
      ColourMode.mix => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PaintPot(colour: _round.mix!.$1, size: 80),
          const Text(' + ', style: TextStyle(fontSize: 40)),
          PaintPot(colour: _round.mix!.$2, size: 80),
          const Text(' = ', style: TextStyle(fontSize: 40)),
          _revealed
              ? PaintPot(colour: answer, size: 80)
              : const Text('❓', style: TextStyle(fontSize: 60)),
        ],
      ),
    };
    final hindi = answer == 'grey' ? 'स्लेटी' : colourNamed(answer).hindi;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  show,
                  if (_revealed)
                    Text(
                      '$answer · $hindi',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final name in _round.options)
              Bouncy(
                key: ValueKey('option-$name'),
                semanticLabel: name,
                size: _round.options.length > 3 ? 76 : 92,
                color: Colors.transparent,
                shake: _shake[name] ?? 0,
                onTap: () => _pick(name),
                child: PaintPot(colour: name, size: 76),
              ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

String _cap(String s) => s[0].toUpperCase() + s.substring(1);

/// A round blob of paint with a little shine.
class PaintPot extends StatelessWidget {
  const PaintPot({super.key, required this.colour, this.size = 72});

  final String colour;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = Color(colourArgb(colour));
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: [BoxShadow(color: c.withValues(alpha: 0.6), blurRadius: 14)],
      ),
      alignment: const Alignment(-0.4, -0.45),
      child: Container(
        width: size * 0.22,
        height: size * 0.14,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(size),
        ),
      ),
    );
  }
}
