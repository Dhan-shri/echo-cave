import 'dart:math';

/// Pure game logic for every chamber in Echo Cave.
///
/// Nothing here touches Flutter, so each generator can be unit tested with a
/// seeded [Random]. Every generator takes the chamber's [level] (1 to
/// [maxLevel], which grows as the child earns 3 stars) and the [round] within
/// one visit (0 to 4). New kinds of question appear at higher levels, so the
/// games keep changing as the child improves.

const maxLevel = 10;

/// Picks [count] distinct values from [pool], always including [answer],
/// and returns them shuffled.
List<T> optionsWith<T>(T answer, List<T> pool, int count, Random random) {
  final others = pool.toSet().where((e) => e != answer).toList()
    ..shuffle(random);
  final options = <T>[answer, ...others.take(count - 1)]..shuffle(random);
  return options;
}

/// Three numbers close to [answer], so the child has to really count.
List<int> nearbyOptions(int answer, Random random, {int step = 1}) {
  final pool = [
    for (var d = -2; d <= 2; d++)
      if (answer + d * step > 0) answer + d * step,
  ];
  return optionsWith(answer, pool, 3, random);
}

/// Deals items without repeats until every item has been used once, then
/// reshuffles. Keeps questions fresh across rounds and visits.
class Deck<T> {
  Deck(this.items, this.random);

  final List<T> items;
  final Random random;
  final List<T> _pile = [];

  T draw({bool Function(T)? where}) {
    if (_pile.isEmpty) _pile.addAll([...items]..shuffle(random));
    final index = where == null ? 0 : _pile.indexWhere(where);
    if (index < 0) return _pile.removeAt(0);
    return _pile.removeAt(index);
  }
}

// ---------------------------------------------------------------------------
// Bat Count: counting, then adding groups, then bats flying away.
// ---------------------------------------------------------------------------

enum CountMode { count, add, takeAway }

class CountRound {
  const CountRound({
    required this.mode,
    required this.first,
    this.second = 0,
    required this.options,
  });

  final CountMode mode;

  /// Bats to count, the first group to add, or the bats at the start.
  final int first;

  /// The second group to add, or how many bats flew away.
  final int second;
  final List<int> options;

  int get answer => switch (mode) {
    CountMode.count => first,
    CountMode.add => first + second,
    CountMode.takeAway => first - second,
  };
}

CountRound makeCountRound(int level, int round, Random random) {
  final modes = <CountMode>[
    if (level < 7) CountMode.count,
    if (level >= 5) CountMode.add,
    if (level >= 8) CountMode.takeAway,
  ];
  final mode = modes[(round + random.nextInt(2)) % modes.length];
  switch (mode) {
    case CountMode.count:
      final most = min(10, 2 + level + round);
      final n = 1 + random.nextInt(most);
      return CountRound(
        mode: mode,
        first: n,
        options: nearbyOptions(n, random),
      );
    case CountMode.add:
      final most = level < 7 ? 10 : (level < 9 ? 15 : 20);
      final a = 1 + random.nextInt(most ~/ 2);
      final b = 1 + random.nextInt(most - a);
      return CountRound(
        mode: mode,
        first: a,
        second: b,
        options: nearbyOptions(a + b, random),
      );
    case CountMode.takeAway:
      final total = 3 + random.nextInt(level < 10 ? 8 : 13);
      final gone = 1 + random.nextInt(total - 1);
      return CountRound(
        mode: mode,
        first: total,
        second: gone,
        options: nearbyOptions(total - gone, random),
      );
  }
}

// ---------------------------------------------------------------------------
// Letter Crystals: first letters, then finding pictures, then small letters.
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
  WordCard('🐜', 'Ant', 'चींटी'),
  WordCard('✈️', 'Aeroplane', 'हवाई जहाज़'),
  WordCard('⚽', 'Ball', 'गेंद'),
  WordCard('🍌', 'Banana', 'केला'),
  WordCard('🚌', 'Bus', 'बस'),
  WordCard('🐱', 'Cat', 'बिल्ली'),
  WordCard('🐄', 'Cow', 'गाय'),
  WordCard('🚗', 'Car', 'गाड़ी'),
  WordCard('🐶', 'Dog', 'कुत्ता'),
  WordCard('🦆', 'Duck', 'बत्तख'),
  WordCard('🥁', 'Drum', 'ढोल'),
  WordCard('🐘', 'Elephant', 'हाथी'),
  WordCard('🥚', 'Egg', 'अंडा'),
  WordCard('🐟', 'Fish', 'मछली'),
  WordCard('🌸', 'Flower', 'फूल'),
  WordCard('🐸', 'Frog', 'मेंढक'),
  WordCard('🍇', 'Grapes', 'अंगूर'),
  WordCard('🐐', 'Goat', 'बकरी'),
  WordCard('🏠', 'House', 'घर'),
  WordCard('🐴', 'Horse', 'घोड़ा'),
  WordCard('🎩', 'Hat', 'टोपी'),
  WordCard('🍦', 'Ice cream', 'आइसक्रीम'),
  WordCard('🧃', 'Juice', 'जूस'),
  WordCard('🪼', 'Jellyfish', 'जेलीफ़िश'),
  WordCard('🪁', 'Kite', 'पतंग'),
  WordCard('🔑', 'Key', 'चाबी'),
  WordCard('🦁', 'Lion', 'शेर'),
  WordCard('🍋', 'Lemon', 'नींबू'),
  WordCard('🥭', 'Mango', 'आम'),
  WordCard('🐒', 'Monkey', 'बंदर'),
  WordCard('🌙', 'Moon', 'चाँद'),
  WordCard('🥜', 'Nut', 'मेवा'),
  WordCard('👃', 'Nose', 'नाक'),
  WordCard('🦉', 'Owl', 'उल्लू'),
  WordCard('🍊', 'Orange', 'संतरा'),
  WordCard('🦜', 'Parrot', 'तोता'),
  WordCard('🦚', 'Peacock', 'मोर'),
  WordCard('🍐', 'Pear', 'नाशपाती'),
  WordCard('👑', 'Queen', 'रानी'),
  WordCard('🌈', 'Rainbow', 'इंद्रधनुष'),
  WordCard('🐇', 'Rabbit', 'खरगोश'),
  WordCard('☀️', 'Sun', 'सूरज'),
  WordCard('⭐', 'Star', 'तारा'),
  WordCard('🐍', 'Snake', 'साँप'),
  WordCard('🐯', 'Tiger', 'बाघ'),
  WordCard('🌳', 'Tree', 'पेड़'),
  WordCard('🍅', 'Tomato', 'टमाटर'),
  WordCard('☂️', 'Umbrella', 'छाता'),
  WordCard('🎻', 'Violin', 'वायलिन'),
  WordCard('🍉', 'Watermelon', 'तरबूज'),
  WordCard('⌚', 'Watch', 'घड़ी'),
  WordCard('🪀', 'Yo-yo', 'यो-यो'),
  WordCard('🦓', 'Zebra', 'ज़ेबरा'),
];

final _allLetters = wordCards.map((c) => c.letter).toSet().toList();

enum LetterMode {
  /// See a picture, pick its first letter.
  firstLetter,

  /// See a letter, pick the picture that starts with it.
  findPicture,
}

class LetterRound {
  const LetterRound({
    required this.mode,
    required this.card,
    this.letterOptions = const [],
    this.cardOptions = const [],
    this.lowercase = false,
  });

  final LetterMode mode;
  final WordCard card;
  final List<String> letterOptions;
  final List<WordCard> cardOptions;

  /// Shows small letters (a, b, c) instead of capitals.
  final bool lowercase;

  String show(String letter) => lowercase ? letter.toLowerCase() : letter;
}

LetterRound makeLetterRound(
  int level,
  int round,
  Random random, {
  Deck<WordCard>? deck,
}) {
  final card = (deck ?? Deck(wordCards, random)).draw();
  final findPicture = level >= 4 && (round + level).isOdd;
  final count = level == 1 && round < 3 ? 3 : 4;
  if (findPicture) {
    final others = wordCards.where((c) => c.letter != card.letter).toList()
      ..shuffle(random);
    final options = [card, ...others.take(level >= 7 ? 3 : 2)]..shuffle(random);
    return LetterRound(
      mode: LetterMode.findPicture,
      card: card,
      cardOptions: options,
      lowercase: level >= 7,
    );
  }
  return LetterRound(
    mode: LetterMode.firstLetter,
    card: card,
    letterOptions: optionsWith(card.letter, _allLetters, count, random),
    lowercase: level >= 7,
  );
}

// ---------------------------------------------------------------------------
// Pattern Path: colour patterns, then number patterns (skip counting).
// ---------------------------------------------------------------------------

const patternItems = <String>['🔴', '🔵', '🟡', '🟢', '🟣', '🟠'];

/// Pattern shapes, from easiest to hardest. Each letter stands for one item.
const patternShapes = <String>['AB', 'AAB', 'ABB', 'ABC', 'AABB', 'ABCB'];

class PatternRound {
  const PatternRound(
    this.shown,
    this.answer,
    this.options, {
    this.numbers = false,
  });

  /// The visible part of the pattern. The next item is hidden.
  final List<String> shown;
  final String answer;
  final List<String> options;

  /// True for number patterns such as 2, 4, 6, 8.
  final bool numbers;
}

PatternRound makePatternRound(int level, int round, Random random) {
  if (level >= 6 && round.isEven) return _numberPattern(level, random);
  final shapeIndex = min(
    patternShapes.length - 1,
    (level - 1) ~/ 2 + round ~/ 2 + random.nextInt(2),
  );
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

PatternRound _numberPattern(int level, Random random) {
  final steps = level < 8 ? [1, 2] : [2, 5, 10];
  final step = steps[random.nextInt(steps.length)];
  final start = step * (1 + random.nextInt(level < 8 ? 3 : 5));
  final shown = List<int>.generate(4, (i) => start + i * step);
  final answer = start + 4 * step;
  return PatternRound(
    [for (final n in shown) '$n'],
    '$answer',
    [for (final n in nearbyOptions(answer, random, step: step)) '$n'],
    numbers: true,
  );
}

// ---------------------------------------------------------------------------
// Shadow Match: more shapes, then shapes all in one colour.
// ---------------------------------------------------------------------------

enum CaveShape { circle, square, triangle, star, heart, hexagon, moon, diamond }

class ShadowRound {
  const ShadowRound(this.shapes, this.shadows, {this.oneColour = false});

  /// The shapes the child drags, in display order.
  final List<CaveShape> shapes;

  /// The same shapes, shuffled, as shadows to drop onto.
  final List<CaveShape> shadows;

  /// All shapes share one colour, so only the outline helps.
  final bool oneColour;
}

ShadowRound makeShadowRound(int level, int round, Random random) {
  final count = min(5, 2 + (level - 1) ~/ 2 + (round >= 3 ? 1 : 0));
  final all = [...CaveShape.values]..shuffle(random);
  final shapes = all.take(count).toList();
  final shadows = [...shapes]..shuffle(random);
  return ShadowRound(shapes, shadows, oneColour: level >= 4);
}

// ---------------------------------------------------------------------------
// Echo Memory: longer tunes, then six crystals.
// ---------------------------------------------------------------------------

int memoryCrystalsFor(int level) => level >= 5 ? 6 : 4;

List<int> makeMemorySequence(int level, int round, Random random) {
  final length = min(9, 2 + round + (level - 1) ~/ 2);
  final crystals = memoryCrystalsFor(level);
  return List<int>.generate(length, (_) => random.nextInt(crystals));
}

// ---------------------------------------------------------------------------
// Stars and levels.
// ---------------------------------------------------------------------------

int starsFor(int mistakes) {
  if (mistakes <= 1) return 3;
  if (mistakes <= 4) return 2;
  return 1;
}

/// Three stars moves the chamber up a level. Fewer stars keeps the level, so
/// a child who is finding it hard keeps practising at the same step.
int nextLevel(int level, int stars) =>
    stars == 3 ? min(maxLevel, level + 1) : level;

// ---------------------------------------------------------------------------
// Colour Splash: hear a colour and find it, name an object's colour, then
// mix two paints to make a new colour.
// ---------------------------------------------------------------------------

class CaveColour {
  const CaveColour(this.name, this.hindi, this.argb, this.things);
  final String name;
  final String hindi;
  final int argb;

  /// Everyday things that are this colour, as emoji with their names.
  final List<(String, String)> things;
}

const caveColours = <CaveColour>[
  CaveColour('red', 'लाल', 0xFFE53935, [
    ('🍎', 'apple'),
    ('🍅', 'tomato'),
    ('🍓', 'strawberry'),
  ]),
  CaveColour('blue', 'नीला', 0xFF1E88E5, [
    ('🐳', 'whale'),
    ('🫐', 'blueberries'),
    ('💧', 'water drop'),
  ]),
  CaveColour('yellow', 'पीला', 0xFFFDD835, [
    ('🍌', 'banana'),
    ('🌻', 'sunflower'),
    ('🐤', 'chick'),
  ]),
  CaveColour('green', 'हरा', 0xFF43A047, [
    ('🐸', 'frog'),
    ('🥒', 'cucumber'),
    ('🍀', 'leaf'),
  ]),
  CaveColour('orange', 'नारंगी', 0xFFFB8C00, [
    ('🥕', 'carrot'),
    ('🍊', 'orange'),
    ('🦊', 'fox'),
  ]),
  CaveColour('purple', 'बैंगनी', 0xFF8E24AA, [
    ('🍆', 'brinjal'),
    ('🍇', 'grapes'),
    ('☂️', 'umbrella'),
  ]),
  CaveColour('pink', 'गुलाबी', 0xFFF06292, [
    ('🌸', 'flower'),
    ('🐷', 'pig'),
    ('🦩', 'flamingo'),
  ]),
  CaveColour('brown', 'भूरा', 0xFF795548, [
    ('🐻', 'bear'),
    ('🥔', 'potato'),
    ('🌰', 'chestnut'),
  ]),
  CaveColour('white', 'सफ़ेद', 0xFFFAFAFA, [
    ('🥛', 'milk'),
    ('☁️', 'cloud'),
    ('🐑', 'sheep'),
  ]),
  CaveColour('black', 'काला', 0xFF212121, [
    ('🐈‍⬛', 'black cat'),
    ('🎱', 'ball'),
    ('🕷️', 'spider'),
  ]),
];

CaveColour colourNamed(String name) =>
    caveColours.firstWhere((c) => c.name == name);

/// Paint mixes a child can try: two colours and what they make.
const colourMixes = <(String, String, String)>[
  ('red', 'yellow', 'orange'),
  ('blue', 'yellow', 'green'),
  ('red', 'blue', 'purple'),
  ('red', 'white', 'pink'),
  ('black', 'white', 'grey'),
];

enum ColourMode {
  /// "Tap the blue crystal!" The child hears the colour's name.
  findColour,

  /// "What colour is the banana?" Pick the right paint.
  nameThing,

  /// "Red and yellow make…?" Mix two paints.
  mix,
}

class ColourRound {
  const ColourRound({
    required this.mode,
    required this.answer,
    required this.options,
    this.thing,
    this.mix,
  });

  final ColourMode mode;

  /// Name of the right colour (may be "grey", which only appears in mixes).
  final String answer;

  /// Colour names to choose from.
  final List<String> options;

  /// For [ColourMode.nameThing]: the emoji and its name.
  final (String, String)? thing;

  /// For [ColourMode.mix]: the two paints being mixed.
  final (String, String)? mix;
}

/// ARGB for any colour the games show, including mix-only grey.
int colourArgb(String name) =>
    name == 'grey' ? 0xFF9E9E9E : colourNamed(name).argb;

ColourRound makeColourRound(int level, int round, Random random) {
  final modes = <ColourMode>[
    ColourMode.findColour,
    if (level >= 2) ColourMode.nameThing,
    if (level >= 6) ColourMode.mix,
  ];
  final mode = modes[(round + random.nextInt(2)) % modes.length];
  // Start with the four main colours, then add more as the level grows.
  final known = caveColours.take(min(caveColours.length, 3 + level)).toList();
  final count = min(level < 3 ? 3 : 4, known.length);
  switch (mode) {
    case ColourMode.findColour:
      final c = known[random.nextInt(known.length)];
      return ColourRound(
        mode: mode,
        answer: c.name,
        options: optionsWith(
          c.name,
          [for (final k in known) k.name],
          count,
          random,
        ),
      );
    case ColourMode.nameThing:
      final c = known[random.nextInt(known.length)];
      final thing = c.things[random.nextInt(c.things.length)];
      return ColourRound(
        mode: mode,
        answer: c.name,
        thing: thing,
        options: optionsWith(
          c.name,
          [for (final k in known) k.name],
          count,
          random,
        ),
      );
    case ColourMode.mix:
      final m = colourMixes[random.nextInt(colourMixes.length)];
      final pool = ['orange', 'green', 'purple', 'pink', 'grey', 'brown'];
      return ColourRound(
        mode: mode,
        answer: m.$3,
        mix: (m.$1, m.$2),
        options: optionsWith(m.$3, pool, 3, random),
      );
  }
}
