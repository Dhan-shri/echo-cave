import 'dart:math';

import 'package:echo_cave/logic/rewards.dart';
import 'package:echo_cave/state/progress.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('progress survives a save and reload', () {
    String? saved;
    final p = Progress(onSave: (json) => saved = json, random: Random(1));
    for (var i = 0; i < 12; i++) {
      p.addCrystal();
    }
    p.finishChamber(Chamber.bats, 3);
    p.markWelcomed();

    final again = Progress()..loadJson(saved);
    expect(again.crystals, 12);
    expect(again.levelFor(Chamber.bats), 2);
    expect(again.starsFor(Chamber.bats), 3);
    expect(again.collected.length, p.collected.length);
    expect(again.welcomed, isTrue);
  });

  test('a broken save starts fresh instead of crashing', () {
    final p = Progress()..loadJson('{not json');
    expect(p.crystals, 0);
  });

  test('chambers open as crystals grow', () {
    final p = Progress();
    expect(p.isUnlocked(Chamber.bats), isTrue);
    expect(p.isUnlocked(Chamber.colours), isFalse);
    for (var i = 0; i < Chamber.colours.unlockAt; i++) {
      p.addCrystal();
    }
    expect(p.isUnlocked(Chamber.colours), isTrue);
  });

  test('daily quest builds a streak over days and breaks after a gap', () {
    var now = DateTime(2026, 12, 20, 10);
    final p = Progress(clock: () => now, random: Random(2));

    void playDay() {
      for (var i = 0; i < dailyGoal; i++) {
        p.addCrystal();
      }
    }

    // The quest-finishing crystal gives a bonus sticker.
    for (var i = 0; i < dailyGoal - 1; i++) {
      expect(p.addCrystal().questDone, isFalse);
    }
    final done = p.addCrystal();
    expect(done.questDone, isTrue);
    expect(done.sticker, isNotNull);
    expect(p.streak, 1);
    expect(p.questDoneToday, isTrue);

    now = DateTime(2026, 12, 21, 9);
    expect(p.todayCrystals, 0);
    expect(p.streak, 1); // Still alive the next day.
    playDay();
    expect(p.streak, 2);

    now = DateTime(2026, 12, 24, 9); // Missed two days.
    expect(p.streak, 0);
    playDay();
    expect(p.streak, 1);
  });

  test('stickers come with good visits and unlock outfits', () {
    final p = Progress(random: Random(3));
    expect(p.finishChamber(Chamber.bats, 1).sticker, isNull);
    final first = p.finishChamber(Chamber.bats, 2);
    expect(first.sticker, isNotNull);
    final second = p.finishChamber(Chamber.bats, 3);
    expect(second.newOutfit?.id, 'bow');
    p.wear(outfitById('bow'));
    expect(p.outfit.emoji, '🎀');
    p.wear(outfitById('crown')); // Locked: ignored.
    expect(p.outfit.id, 'bow');
  });

  test('an outfit unlocked by the quest bonus is announced', () {
    final p = Progress(random: Random(5));
    p.finishChamber(Chamber.bats, 3); // 1 sticker.
    final before = p.collected.length;
    for (var i = 0; i < dailyGoal; i++) {
      p.addCrystal(); // Quest bonus: sticker 2, which unlocks the bow.
    }
    final r = p.finishChamber(Chamber.bats, 3, stickersBefore: before);
    expect(p.collected, hasLength(3));
    expect(r.newOutfit?.id, 'bow');
  });

  test('every sticker is found once, then none are left', () {
    final p = Progress(random: Random(4));
    final found = <String>{};
    for (var i = 0; i < stickers.length + 3; i++) {
      final s = p.finishChamber(Chamber.letters, 3).sticker;
      if (s != null) found.add(s.name);
    }
    expect(found.length, stickers.length);
  });

  test('start over clears everything', () {
    final p = Progress()..addCrystal();
    p.finishChamber(Chamber.bats, 3);
    p.resetAll();
    expect(p.crystals, 0);
    expect(p.levelFor(Chamber.bats), 1);
    expect(p.collected, isEmpty);
  });
}
