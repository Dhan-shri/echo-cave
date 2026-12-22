import 'package:echo_cave/games/bat_count.dart';
import 'package:echo_cave/games/colour_splash.dart';
import 'package:echo_cave/games/echo_memory.dart';
import 'package:echo_cave/games/letter_crystals.dart';
import 'package:echo_cave/games/pattern_path.dart';
import 'package:echo_cave/games/shadow_match.dart';
import 'package:echo_cave/main.dart';
import 'package:echo_cave/screens/sticker_book_screen.dart';
import 'package:echo_cave/state/progress.dart';
import 'package:echo_cave/state/voice.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// A child who has seen the welcome and found [crystals] crystals.
Progress player({int crystals = 0, int level = 1}) => Progress()
  ..loadJson(
    '{"crystals":$crystals,"welcomed":true,'
    '"levels":{${Chamber.values.map((c) => '"${c.name}":$level').join(',')}}}',
  );

/// Goonj never stops flapping, so pump time instead of settling.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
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
  await settle(tester);
}

void main() {
  testWidgets('first launch shows the welcome, then the cave', (tester) async {
    phone(tester);
    final progress = Progress();
    final voice = RecordingVoice();
    await tester.pumpWidget(EchoCaveApp(progress: progress, voice: voice));
    await settle(tester);
    expect(voice.said.first, contains('I am Goonj'));
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('welcome-next')));
      await settle(tester);
    }
    expect(progress.welcomed, isTrue);
    expect(find.text('Echo Cave'), findsOneWidget);
    expect(find.byKey(const ValueKey('quest')), findsOneWidget);
  });

  testWidgets('locked doors say how many crystals are needed', (tester) async {
    phone(tester);
    final voice = RecordingVoice();
    await tester.pumpWidget(
      EchoCaveApp(progress: player(crystals: 2), voice: voice),
    );
    await settle(tester);
    await openDoor(tester, Chamber.memory);
    expect(find.byType(EchoMemoryGame), findsNothing);
    expect(voice.said.last, 'Find 38 more crystals to open this door!');
  });

  final games = {
    Chamber.bats: BatCountGame,
    Chamber.letters: LetterCrystalsGame,
    Chamber.colours: ColourSplashGame,
    Chamber.shadows: ShadowMatchGame,
    Chamber.patterns: PatternPathGame,
    Chamber.memory: EchoMemoryGame,
  };

  for (final level in [1, 6, 10]) {
    for (final entry in games.entries) {
      testWidgets('${entry.key.title} opens and plays at level $level', (
        tester,
      ) async {
        phone(tester);
        await tester.pumpWidget(
          EchoCaveApp(
            progress: player(crystals: 60, level: level),
            voice: RecordingVoice(),
          ),
        );
        await settle(tester);
        await openDoor(tester, entry.key);
        expect(find.byType(entry.value), findsOneWidget);
        expect(find.text('Level $level'), findsOneWidget);
        expect(tester.takeException(), isNull);
        // Let any timers (Echo Memory's tune) finish.
        await tester.pump(const Duration(seconds: 12));
      });
    }
  }

  testWidgets('a right answer in Bat Count earns a crystal and a cheer', (
    tester,
  ) async {
    phone(tester);
    final progress = player();
    final voice = RecordingVoice();
    await tester.pumpWidget(EchoCaveApp(progress: progress, voice: voice));
    await settle(tester);
    await openDoor(tester, Chamber.bats);

    final bats = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('bat-'),
    );
    final count = bats.evaluate().length;
    await tester.tap(bats.first);
    await tester.pump();
    expect(find.text('1!'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('option-$count')));
    await tester.pump();
    expect(progress.crystals, 1);
    expect(progress.todayCrystals, 1);
    expect(
      voice.said.last,
      endsWith(count == 1 ? 'There is 1 bat!' : 'There are $count bats!'),
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Goonj can be muted', (tester) async {
    phone(tester);
    final voice = RecordingVoice();
    await tester.pumpWidget(EchoCaveApp(progress: player(), voice: voice));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('mute')));
    await tester.pump();
    expect(voice.muted, isTrue);
    final before = voice.said.length;
    await voice.say('Hello');
    expect(voice.said.length, before);
  });

  testWidgets('sticker book shows found stickers and outfits', (tester) async {
    phone(tester);
    final progress = player()
      ..finishChamber(Chamber.bats, 3)
      ..finishChamber(Chamber.bats, 3);
    await tester.pumpWidget(
      EchoCaveApp(progress: progress, voice: RecordingVoice()),
    );
    await settle(tester);
    final button = find.byKey(const ValueKey('stickers'));
    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(button);
    await tester.pump();
    await tester.tap(button);
    await settle(tester);
    expect(find.byType(StickerBookScreen), findsOneWidget);
    expect(find.text('2/30'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('outfit-bow')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('outfit-bow')));
    await tester.pump();
    expect(progress.outfit.id, 'bow');
  });
}
