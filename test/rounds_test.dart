import 'dart:math';

import 'package:echo_cave/logic/rounds.dart';
import 'package:echo_cave/state/voice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Bat Count rounds', () {
    test('options always contain the answer, no repeats', () {
      final random = Random(1);
      for (var round = 0; round < 5; round++) {
        for (var i = 0; i < 50; i++) {
          final r = makeCountRound(round, random);
          expect(r.options, contains(r.count));
          expect(r.options.toSet().length, 3);
          expect(r.count, inInclusiveRange(1, 10));
        }
      }
    });

    test('first round stays small', () {
      final random = Random(2);
      for (var i = 0; i < 100; i++) {
        expect(makeCountRound(0, random).count, lessThanOrEqualTo(4));
      }
    });
  });

  group('Letter Crystals rounds', () {
    test('right letter is offered and later rounds offer four', () {
      final random = Random(3);
      for (var round = 0; round < 5; round++) {
        final r = makeLetterRound(round, random);
        expect(r.options, contains(r.card.letter));
        expect(r.options.length, round < 3 ? 3 : 4);
        expect(r.options.toSet().length, r.options.length);
      }
    });

    test('never repeats the previous picture', () {
      final random = Random(4);
      var previous = makeLetterRound(0, random).card;
      for (var i = 0; i < 100; i++) {
        final next = makeLetterRound(1, random, avoid: previous).card;
        expect(next, isNot(previous));
        previous = next;
      }
    });
  });

  group('Pattern Path rounds', () {
    test('the hidden item continues the pattern', () {
      final random = Random(5);
      for (var round = 0; round < 5; round++) {
        for (var i = 0; i < 50; i++) {
          final r = makePatternRound(round, random);
          expect(r.options, contains(r.answer));
          expect(r.options.toSet().length, 3);
          // Find the pattern's period and check the answer fits it.
          final full = [...r.shown, r.answer];
          final period = List.generate(full.length, (p) => p + 1).firstWhere(
            (p) => List.generate(
              full.length,
              (j) => j,
            ).every((j) => full[j] == full[j % p]),
          );
          expect(
            period,
            lessThan(full.length),
            reason: 'pattern ${r.shown} should repeat',
          );
        }
      }
    });
  });

  group('Shadow Match rounds', () {
    test('shadows are the same shapes, more shapes later', () {
      final random = Random(6);
      expect(makeShadowRound(0, random).shapes.length, 2);
      expect(makeShadowRound(4, random).shapes.length, 4);
      final r = makeShadowRound(3, random);
      expect(r.shadows.toSet(), r.shapes.toSet());
    });
  });

  test('memory tune grows each round', () {
    final random = Random(7);
    expect(makeMemorySequence(0, random).length, 2);
    expect(makeMemorySequence(4, random).length, 6);
    expect(
      makeMemorySequence(4, random).every((n) => n < memoryCrystalCount),
      isTrue,
    );
  });

  test('stars reward few mistakes', () {
    expect(starsFor(0), 3);
    expect(starsFor(3), 2);
    expect(starsFor(9), 1);
  });

  test('Goonj does not read emoji aloud', () {
    expect(speakable('Shabash! 🎉'), 'Shabash!');
    expect(speakable('Oops! Try again 💜'), 'Oops! Try again');
    expect(speakable('🥭 आम'), 'आम');
  });
}
