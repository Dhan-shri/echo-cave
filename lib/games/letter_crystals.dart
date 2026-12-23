import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import '../widgets/bouncy.dart';
import 'game_base.dart';

/// Letter Crystals: match pictures and letters. First the child picks the
/// letter a picture starts with, later finds the picture for a letter, and
/// at higher levels uses small letters.
class LetterCrystalsGame extends StatefulWidget {
  const LetterCrystalsGame({super.key});

  @override
  State<LetterCrystalsGame> createState() => _LetterCrystalsGameState();
}

class _LetterCrystalsGameState extends GameState<LetterCrystalsGame> {
  /// Shared across visits, so no picture repeats until all have been seen.
  static final Deck<WordCard> _deck = Deck(wordCards, Random());
  late LetterRound _round;
  final Map<String, int> _shake = {};
  bool _revealed = false;

  @override
  Chamber get chamber => Chamber.letters;

  @override
  String get prompt => _round.mode == LetterMode.firstLetter
      ? 'Which letter does it start with?'
      : 'Which picture starts with ${_round.show(_round.card.letter)}?';

  @override
  String get spokenPrompt => _round.mode == LetterMode.firstLetter
      ? 'Which letter does ${_round.card.word} start with?'
      : 'Which picture starts with ${_round.card.letter}?';

  @override
  List<String> get debugAnswer => [
    _round.mode == LetterMode.findPicture
        ? _round.card.word
        : _round.card.letter,
  ];

  @override
  void startRound() {
    _round = makeLetterRound(level, round, random, deck: _deck);
    _shake.clear();
    _revealed = false;
  }

  void _answer(bool right, String key) {
    if (busy) return;
    if (right) {
      setState(() => _revealed = true);
      praiseWords = '${_round.card.letter} for ${_round.card.word}!';
      correct();
    } else {
      setState(() => _shake[key] = (_shake[key] ?? 0) + 1);
      wrong();
    }
  }

  @override
  Widget buildPlay(BuildContext context) {
    final card = _round.card;
    final findPicture = _round.mode == LetterMode.findPicture;
    final word = _revealed ? card.word : '?${card.word.substring(1)}';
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
              child: FittedBox(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (findPicture && !_revealed)
                      Text(
                        _round.show(card.letter),
                        key: const ValueKey('big-letter'),
                        style: TextStyle(
                          fontSize: 110,
                          fontWeight: FontWeight.w900,
                          color: chamber.color,
                        ),
                      )
                    else
                      Text(card.emoji, style: const TextStyle(fontSize: 96)),
                    if (!findPicture || _revealed) ...[
                      const SizedBox(height: 8),
                      Text(
                        word,
                        key: const ValueKey('word'),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        card.hindi,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: findPicture
              ? [
                  for (final option in _round.cardOptions)
                    Bouncy(
                      key: ValueKey('option-${option.word}'),
                      semanticLabel: option.word,
                      size: _round.cardOptions.length > 3 ? 76 : 92,
                      color: Colors.white,
                      shake: _shake[option.word] ?? 0,
                      onTap: () => _answer(option == card, option.word),
                      child: Text(
                        option.emoji,
                        style: const TextStyle(fontSize: 46),
                      ),
                    ),
                ]
              : [
                  for (final letter in _round.letterOptions)
                    Bouncy(
                      key: ValueKey('option-$letter'),
                      semanticLabel: 'Letter $letter',
                      size: _round.letterOptions.length > 3 ? 76 : 92,
                      color: chamber.color,
                      shake: _shake[letter] ?? 0,
                      onTap: () => _answer(letter == card.letter, letter),
                      child: Text(
                        _round.show(letter),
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
