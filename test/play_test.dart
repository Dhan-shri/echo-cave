import 'dart:convert';

import 'package:echo_cave/games/game_base.dart';
import 'package:echo_cave/main.dart';
import 'package:echo_cave/state/progress.dart';
import 'package:echo_cave/state/voice.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Plays every chamber from the cave door to the rewards screen, the way a
/// child would: tapping options, dragging shapes and echoing tunes.

const screens = {
  'small phone': (Size(720, 1280), 2.0), // 360 x 640
  'phone': (Size(1080, 2340), 2.625), // 411 x 891
  'tablet': (Size(1600, 2560), 2.0), // 800 x 1280
};

void useScreen(WidgetTester tester, (Size, double) screen) {
  tester.view.physicalSize = screen.$1;
  tester.view.devicePixelRatio = screen.$2;
  addTearDown(tester.view.reset);
}

Progress player({
  int crystals = 60,
  int level = 1,
  void Function(String)? onSave,
}) => Progress(onSave: onSave)
  ..loadJson(
    jsonEncode({
      'crystals': crystals,
      'welcomed': true,
      'levels': {for (final c in Chamber.values) c.name: level},
    }),
  );

Future<void> pumpFor(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openDoor(WidgetTester tester, Chamber chamber) async {
  final door = find.byKey(ValueKey('door-${chamber.name}'));
  await tester.scrollUntilVisible(
    door,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(door);
  await tester.pump();
  await tester.tap(door);
  await pumpFor(tester, 800);
}

GameState<StatefulWidget> gameState(WidgetTester tester) => tester.state(
  find.byWidgetPredicate(
    (w) => w is StatefulWidget && tester.state(find.byWidget(w)) is GameState,
  ),
) as GameState;

Future<void> answerRound(WidgetTester tester, Chamber chamber) async {
  final game = gameState(tester);
  final answer = game.debugAnswer;
  switch (chamber) {
    case Chamber.shadows:
      for (final name in answer) {
        final from = tester.getCenter(find.byKey(ValueKey('shape-$name')));
        final to = tester.getCenter(find.byKey(ValueKey('shadow-$name')));
        final gesture = await tester.startGesture(from);
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveTo(Offset.lerp(from, to, 0.5)!);
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.moveTo(to);
        await tester.pump(const Duration(milliseconds: 50));
        await gesture.up();
        await tester.pump(const Duration(milliseconds: 100));
      }
    case Chamber.memory:
      // Wait for Goonj to finish the tune: 600 ms, then 650 ms a note.
      await pumpFor(tester, 900 + answer.length * 650);
      for (final n in answer) {
        await tester.tap(find.byKey(ValueKey('crystal-$n')));
        await tester.pump(const Duration(milliseconds: 100));
      }
    default:
      final option = find.byKey(ValueKey('option-${answer.single}'));
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pump();
  }
  // Praise and confetti, then the next round.
  await pumpFor(tester, 1700);
}

void main() {
  for (final screen in screens.entries) {
    for (final level in [1, 5, 10]) {
      for (final chamber in Chamber.values) {
        testWidgets(
          '${chamber.title} plays to the end at level $level on a ${screen.key}',
          (tester) async {
            useScreen(tester, screen.value);
            final voice = RecordingVoice();
            final progress = player(level: level);
            await tester.pumpWidget(
              EchoCaveApp(progress: progress, voice: voice),
            );
            await tester.pump();
            await openDoor(tester, chamber);
            expect(find.text('Level $level'), findsOneWidget);

            for (var round = 0; round < roundsPerChamber; round++) {
              await answerRound(tester, chamber);
              expect(tester.takeException(), isNull);
            }

            expect(find.text('Chamber complete!'), findsOneWidget);
            expect(find.text('⭐ ⭐ ⭐'), findsOneWidget);
            expect(progress.crystals, 60 + roundsPerChamber);
            expect(progress.starsFor(chamber), 3);
            expect(progress.levelFor(chamber), level < 10 ? level + 1 : 10);
            expect(progress.collected, hasLength(1));
            if (level < 10) {
              expect(find.textContaining('Level up!'), findsOneWidget);
            }
            expect(voice.said.last, contains('Chamber complete!'));

            // Play again starts the next level.
            await tester.tap(find.text('Play again'));
            await pumpFor(tester, 800);
            expect(
              find.text('Level ${progress.levelFor(chamber)}'),
              findsOneWidget,
            );
            await pumpFor(tester, 12000);
          },
        );
      }
    }
  }

  testWidgets('a wrong answer costs a star but no crystal', (tester) async {
    useScreen(tester, screens['phone']!);
    final progress = player(level: 1);
    await tester.pumpWidget(
      EchoCaveApp(progress: progress, voice: RecordingVoice()),
    );
    await tester.pump();
    await openDoor(tester, Chamber.patterns);
    final game = gameState(tester);
    final right = game.debugAnswer.single;
    final wrongOne = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('option-') &&
          (w.key! as ValueKey<String>).value != 'option-$right',
    );
    await tester.tap(wrongOne.first);
    await tester.pump();
    expect(progress.crystals, 60);
    expect(game.mistakes, 1);
    await pumpFor(tester, 500);
  });

  testWidgets('progress is saved and comes back after a restart', (
    tester,
  ) async {
    useScreen(tester, screens['phone']!);
    String? saved;
    final progress = player(crystals: 0, onSave: (json) => saved = json);
    await tester.pumpWidget(
      EchoCaveApp(progress: progress, voice: RecordingVoice()),
    );
    await tester.pump();
    await openDoor(tester, Chamber.bats);
    for (var round = 0; round < roundsPerChamber; round++) {
      await answerRound(tester, Chamber.bats);
    }
    await tester.tap(find.text('Back to cave'));
    await pumpFor(tester, 800);

    final restarted = Progress()..loadJson(saved);
    expect(restarted.crystals, 5);
    expect(restarted.levelFor(Chamber.bats), 2);
    expect(restarted.collected, hasLength(1));
    expect(restarted.todayCrystals, 5);
    expect(restarted.welcomed, isTrue);
  });

  testWidgets('finishing the daily quest gives a streak and bonus sticker', (
    tester,
  ) async {
    useScreen(tester, screens['phone']!);
    final progress = player(crystals: 60);
    await tester.pumpWidget(
      EchoCaveApp(progress: progress, voice: RecordingVoice()),
    );
    await tester.pump();
    for (final chamber in [Chamber.bats, Chamber.colours]) {
      await openDoor(tester, chamber);
      for (var round = 0; round < roundsPerChamber; round++) {
        await answerRound(tester, chamber);
      }
      if (chamber == Chamber.colours) {
        expect(find.textContaining('Daily quest done!'), findsOneWidget);
      }
      await tester.tap(find.text('Back to cave'));
      await pumpFor(tester, 800);
    }
    expect(progress.questDoneToday, isTrue);
    expect(progress.streak, 1);
    expect(progress.collected, hasLength(3)); // 2 visits + quest bonus.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await pumpFor(tester, 500);
    expect(find.text('🔥 1'), findsOneWidget);
  });
}
