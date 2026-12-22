import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/bouncy.dart';
import 'game_base.dart';

/// Letter Crystals: a picture appears in the cave wall. Which letter does
/// its name start with? Hindi words are shown as a friendly hint.
class LetterCrystalsGame extends StatefulWidget {
  const LetterCrystalsGame({super.key});

  @override
  State<LetterCrystalsGame> createState() => _LetterCrystalsGameState();
}

class _LetterCrystalsGameState extends GameState<LetterCrystalsGame> {
  late LetterRound _round;
  final Map<String, int> _shake = {};
  bool _revealed = false;

  @override
  Chamber get chamber => Chamber.letters;

  @override
  String get prompt => 'Which letter does it start with?';

  @override
  String get spokenPrompt =>
      'Which letter does ${_round.card.word} start with?';

  @override
  void startRound() {
    final previous = round == 0 ? null : _round.card;
    _round = makeLetterRound(round, random, avoid: previous);
    _shake.clear();
    _revealed = false;
  }

  void _pick(String letter) {
    if (busy) return;
    if (letter == _round.card.letter) {
      setState(() => _revealed = true);
      praiseWords = '${_round.card.letter} for ${_round.card.word}!';
      correct();
    } else {
      setState(() => _shake[letter] = (_shake[letter] ?? 0) + 1);
      wrong();
    }
  }

  @override
  Widget buildPlay(BuildContext context) {
    final card = _round.card;
    final hidden = '?${card.word.substring(1)}';
    return Column(
      children: [
        Expanded(
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: chamber.color, width: 3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(card.emoji, style: const TextStyle(fontSize: 96)),
                  const SizedBox(height: 8),
                  Text(
                    _revealed ? card.word : hidden,
                    key: const ValueKey('word'),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    card.hindi,
                    style: const TextStyle(fontSize: 20, color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (final letter in _round.options)
              Bouncy(
                key: ValueKey('option-$letter'),
                semanticLabel: 'Letter $letter',
                size: _round.options.length > 3 ? 76 : 92,
                color: chamber.color,
                shake: _shake[letter] ?? 0,
                onTap: () => _pick(letter),
                child: Text(
                  letter,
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
