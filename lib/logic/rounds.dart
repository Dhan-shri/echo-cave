import 'dart:math';

/// Pure game logic for every chamber in Echo Cave.
///
/// Nothing here touches Flutter, so each generator can be unit tested with a
/// seeded [Random]. Difficulty grows with the round number (0-based).

/// Picks [count] distinct values from [pool], always including [answer],
/// and returns them shuffled.
List<T> optionsWith<T>(T answer, List<T> pool, int count, Random random) {
  final others = pool.where((e) => e != answer).toList()..shuffle(random);
  final options = <T>[answer, ...others.take(count - 1)]..shuffle(random);
  return options;
}

// ---------------------------------------------------------------------------
// Bat Count: count the bats, tap the right number.
// ---------------------------------------------------------------------------

class CountRound {
  const CountRound(this.count, this.options);
  final int count;
  final List<int> options;
}

CountRound makeCountRound(int round, Random random) {
  // Round 0 counts up to 4, the last round up to 10.
  final maxCount = min(10, 4 + round * 2);
  final count = 1 + random.nextInt(maxCount);
  final pool = List<int>.generate(maxCount + 2, (i) => i + 1);
  return CountRound(count, optionsWith(count, pool, 3, random));
}

// ---------------------------------------------------------------------------
// Letter Crystals: which letter does this picture start with?
// ---------------------------------------------------------------------------

class WordCard {
  const WordCard(this.emoji, this.word, this.hindi);
  final String emoji;
  final String word;

  /// The same word in Hindi, shown as a small friendly hint.
  final String hindi;
  String get letter => word[0].toUpperCase();
}

const wordCards = <WordCard>[
  WordCard('🍎', 'Apple', 'सेब'),
  WordCard('⚽', 'Ball', 'गेंद'),
  WordCard('🐱', 'Cat', 'बिल्ली'),
  WordCard('🐶', 'Dog', 'कुत्ता'),
  WordCard('🐘', 'Elephant', 'हाथी'),
  WordCard('🐟', 'Fish', 'मछली'),
  WordCard('🍇', 'Grapes', 'अंगूर'),
  WordCard('🏠', 'House', 'घर'),
  WordCard('🍦', 'Ice cream', 'आइसक्रीम'),
  WordCard('🪁', 'Kite', 'पतंग'),
  WordCard('🦁', 'Lion', 'शेर'),
  WordCard('🥭', 'Mango', 'आम'),
  WordCard('🥜', 'Nut', 'मेवा'),
  WordCard('🦉', 'Owl', 'उल्लू'),
  WordCard('🦜', 'Parrot', 'तोता'),
  WordCard('🌈', 'Rainbow', 'इंद्रधनुष'),
  WordCard('☀️', 'Sun', 'सूरज'),
  WordCard('🐯', 'Tiger', 'बाघ'),
  WordCard('☂️', 'Umbrella', 'छाता'),
  WordCard('🚌', 'Bus', 'बस'),
  WordCard('🍉', 'Watermelon', 'तरबूज'),
  WordCard('🦓', 'Zebra', 'ज़ेबरा'),
];

class LetterRound {
  const LetterRound(this.card, this.options);
  final WordCard card;
  final List<String> options;
}

LetterRound makeLetterRound(int round, Random random, {WordCard? avoid}) {
  final choices = wordCards.where((c) => c != avoid).toList();
  final card = choices[random.nextInt(choices.length)];
  final letters = wordCards.map((c) => c.letter).toSet().toList();
  // Later rounds offer four letters instead of three.
  final count = round < 3 ? 3 : 4;
  return LetterRound(card, optionsWith(card.letter, letters, count, random));
}

// ---------------------------------------------------------------------------
// Pattern Path: what comes next in the crystal pattern?
// ---------------------------------------------------------------------------

const patternItems = <String>['🔴', '🔵', '🟡', '🟢', '🟣', '🟠'];

/// Pattern shapes, from easiest to hardest. Each letter stands for one item.
const patternShapes = <String>['AB', 'AAB', 'ABB', 'ABC', 'AABB', 'ABCB'];

class PatternRound {
  const PatternRound(this.shown, this.answer, this.options);

  /// The visible part of the pattern. The next item is hidden.
  final List<String> shown;
  final String answer;
  final List<String> options;
}

PatternRound makePatternRound(int round, Random random) {
  final shapeIndex = min(patternShapes.length - 1, round + random.nextInt(2));
  final shape = patternShapes[shapeIndex];
  final items = [...patternItems]..shuffle(random);
  final codes = shape.split('').toSet().toList();
  final symbol = {for (var i = 0; i < codes.length; i++) codes[i]: items[i]};

  // Show the pattern at least twice, then hide the next item.
  final repeats = shape.length <= 3 ? 2 : 1;
  final shownLength = shape.length * repeats + random.nextInt(shape.length);
  final sequence = List<String>.generate(
    shownLength + 1,
    (i) => symbol[shape[i % shape.length]]!,
  );
  final answer = sequence.removeLast();
  return PatternRound(sequence, answer, optionsWith(answer, items, 3, random));
}

// ---------------------------------------------------------------------------
// Shadow Match: drag each shape onto its shadow.
// ---------------------------------------------------------------------------

enum CaveShape { circle, square, triangle, star, heart, hexagon, moon, diamond }

class ShadowRound {
  const ShadowRound(this.shapes, this.shadows);

  /// The shapes the child drags, in display order.
  final List<CaveShape> shapes;

  /// The same shapes, shuffled, as shadows to drop onto.
  final List<CaveShape> shadows;
}

ShadowRound makeShadowRound(int round, Random random) {
  final count = round < 2 ? 2 : (round < 4 ? 3 : 4);
  final all = [...CaveShape.values]..shuffle(random);
  final shapes = all.take(count).toList();
  final shadows = [...shapes]..shuffle(random);
  return ShadowRound(shapes, shadows);
}

// ---------------------------------------------------------------------------
// Echo Memory: Goonj plays a crystal tune, the child echoes it back.
// ---------------------------------------------------------------------------

const memoryCrystalCount = 4;

List<int> makeMemorySequence(int round, Random random) {
  final length = 2 + round; // 2 notes in round 0, 6 in the last round.
  return List<int>.generate(length, (_) => random.nextInt(memoryCrystalCount));
}

// ---------------------------------------------------------------------------
// Stars for a finished chamber.
// ---------------------------------------------------------------------------

int starsFor(int mistakes) {
  if (mistakes <= 1) return 3;
  if (mistakes <= 4) return 2;
  return 1;
}
