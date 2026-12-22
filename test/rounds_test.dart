import 'dart:math';

import 'package:echo_cave/logic/rounds.dart';
import 'package:echo_cave/state/voice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Bat Count', () {
    test('every level and round has a reachable, offered answer', () {
      final random = Random(1);
      for (var level = 1; level <= maxLevel; level++) {
        for (var round = 0; round < 5; round++) {
          for (var i = 0; i < 30; i++) {
            final r = makeCountRound(level, round, random);
            expect(r.options, contains(r.answer));
            expect(r.options.toSet().length, 3);
            expect(r.answer, greaterThan(0));
            expect(r.answer, lessThanOrEqualTo(20));
          }
        }
      }
    });

    test(
      'level 1 only counts small groups; adding and take-away come later',
      () {
        final random = Random(2);
        final modesAt = <int, Set<CountMode>>{};
        for (var level = 1; level <= maxLevel; level++) {
          for (var i = 0; i < 100; i++) {
            final r = makeCountRound(level, i % 5, random);
            modesAt.putIfAbsent(level, () => {}).add(r.mode);
            if (level == 1) expect(r.first, lessThanOrEqualTo(7));
          }
        }
        expect(modesAt[1], {CountMode.count});
        expect(modesAt[5], contains(CountMode.add));
        expect(modesAt[9], contains(CountMode.takeAway));
        expect(modesAt[9], isNot(contains(CountMode.count)));
      },
    );
  });

  group('Letter Crystals', () {
    test('right answer is always offered', () {
      final random = Random(3);
      for (var level = 1; level <= maxLevel; level++) {
        for (var round = 0; round < 5; round++) {
          final r = makeLetterRound(level, round, random);
          if (r.mode == LetterMode.firstLetter) {
            expect(r.letterOptions, contains(r.card.letter));
            expect(r.letterOptions.toSet().length, r.letterOptions.length);
          } else {
            expect(r.cardOptions, contains(r.card));
            // Only one picture may start with the letter.
            expect(
              r.cardOptions.where((c) => c.letter == r.card.letter).length,
              1,
            );
          }
        }
      }
    });

    test('find-the-picture starts at level 4, small letters at level 7', () {
      final random = Random(4);
      final early = [for (var i = 0; i < 5; i++) makeLetterRound(3, i, random)];
      expect(early.every((r) => r.mode == LetterMode.firstLetter), isTrue);
      final mid = [for (var i = 0; i < 5; i++) makeLetterRound(4, i, random)];
      expect(mid.any((r) => r.mode == LetterMode.findPicture), isTrue);
      expect(makeLetterRound(7, 0, random).show('M'), 'm');
    });

    test('the deck uses every picture before repeating one', () {
      final deck = Deck(wordCards, Random(5));
      final seen = {for (var i = 0; i < wordCards.length; i++) deck.draw()};
      expect(seen.length, wordCards.length);
    });
  });

  group('Colour Splash', () {
    test('answers are offered and mixes are right', () {
      final random = Random(6);
      for (var level = 1; level <= maxLevel; level++) {
        for (var round = 0; round < 5; round++) {
          final r = makeColourRound(level, round, random);
          expect(r.options, contains(r.answer));
          expect(r.options.toSet().length, r.options.length);
          if (r.mode == ColourMode.mix) {
            final mix = colourMixes.firstWhere(
              (m) => m.$1 == r.mix!.$1 && m.$2 == r.mix!.$2,
            );
            expect(r.answer, mix.$3);
          }
          if (r.mode == ColourMode.nameThing) {
            expect(colourNamed(r.answer).things, contains(r.thing));
          }
          for (final o in r.options) {
            expect(colourArgb(o), isNonZero);
          }
        }
      }
    });

    test('mixing only appears from level 6', () {
      final random = Random(7);
      for (var i = 0; i < 100; i++) {
        expect(makeColourRound(5, i % 5, random).mode, isNot(ColourMode.mix));
      }
    });
  });

  group('Pattern Path', () {
    test('colour patterns repeat and number patterns step evenly', () {
      final random = Random(8);
      for (var level = 1; level <= maxLevel; level++) {
        for (var round = 0; round < 5; round++) {
          final r = makePatternRound(level, round, random);
          expect(r.options, contains(r.answer));
          expect(r.options.toSet().length, 3);
          final full = [...r.shown, r.answer];
          if (r.numbers) {
            final n = full.map(int.parse).toList();
            final step = n[1] - n[0];
            for (var i = 1; i < n.length; i++) {
              expect(n[i] - n[i - 1], step);
            }
          } else {
            final period = List.generate(full.length, (p) => p + 1).firstWhere(
              (p) => List.generate(
                full.length,
                (j) => j,
              ).every((j) => full[j] == full[j % p]),
            );
            expect(period, lessThan(full.length));
          }
        }
      }
    });
  });

  group('Shadow Match', () {
    test('more shapes and one colour at higher levels', () {
      final random = Random(9);
      expect(makeShadowRound(1, 0, random).shapes.length, 2);
      expect(makeShadowRound(1, 0, random).oneColour, isFalse);
      final hard = makeShadowRound(10, 4, random);
      expect(hard.shapes.length, 5);
      expect(hard.oneColour, isTrue);
      expect(hard.shadows.toSet(), hard.shapes.toSet());
    });
  });

  test('memory tunes grow with level and round', () {
    final random = Random(10);
    expect(makeMemorySequence(1, 0, random).length, 2);
    expect(makeMemorySequence(10, 4, random).length, lessThanOrEqualTo(9));
    expect(memoryCrystalsFor(5), 6);
    expect(makeMemorySequence(5, 4, random).every((n) => n < 6), isTrue);
  });

  test('three stars levels up, fewer keeps the level', () {
    expect(starsFor(0), 3);
    expect(starsFor(3), 2);
    expect(starsFor(9), 1);
    expect(nextLevel(3, 3), 4);
    expect(nextLevel(3, 2), 3);
    expect(nextLevel(maxLevel, 3), maxLevel);
  });

  test('Goonj does not read emoji aloud', () {
    expect(speakable('Shabash! 🎉'), 'Shabash!');
    expect(speakable('Oops! Try again 💜'), 'Oops! Try again');
    expect(speakable('🥭 आम'), 'आम');
  });
}
