import 'package:flutter/widgets.dart';
import 'package:echo_cave/games/bat_count.dart';
import 'package:echo_cave/games/echo_memory.dart';
import 'package:echo_cave/games/letter_crystals.dart';
import 'package:echo_cave/games/pattern_path.dart';
import 'package:echo_cave/games/shadow_match.dart';
import 'package:echo_cave/main.dart';
import 'package:echo_cave/state/progress.dart';
import 'package:echo_cave/state/voice.dart';
import 'package:flutter_test/flutter_test.dart';

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('home shows Goonj and all five chambers', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      EchoCaveApp(progress: Progress(), voice: RecordingVoice()),
    );
    expect(find.text('Echo Cave'), findsOneWidget);
    expect(find.textContaining('I am Goonj'), findsOneWidget);
    for (final chamber in Chamber.values) {
      await tester.scrollUntilVisible(
        find.text(chamber.title),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text(chamber.title), findsOneWidget);
    }
  });

  final games = {
    Chamber.bats: BatCountGame,
    Chamber.letters: LetterCrystalsGame,
    Chamber.patterns: PatternPathGame,
    Chamber.shadows: ShadowMatchGame,
    Chamber.memory: EchoMemoryGame,
  };

  for (final entry in games.entries) {
    testWidgets('${entry.key.title} opens from its door', (tester) async {
      phone(tester);
      await tester.pumpWidget(
        EchoCaveApp(progress: Progress(), voice: RecordingVoice()),
      );
      final door = find.byKey(ValueKey('door-${entry.key.name}'));
      await tester.scrollUntilVisible(
        door,
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(door);
      // Goonj never stops flapping, so pump time instead of settling.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(entry.value), findsOneWidget);
      expect(find.text(entry.key.title), findsOneWidget);
      // Let any timers (Echo Memory's tune) finish.
      await tester.pump(const Duration(seconds: 10));
    });
  }

  testWidgets('a right answer in Bat Count earns a crystal', (tester) async {
    phone(tester);
    final progress = Progress();
    final voice = RecordingVoice();
    await tester.pumpWidget(EchoCaveApp(progress: progress, voice: voice));
    await tester.tap(find.byKey(const ValueKey('door-bats')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Count the bats on screen, then tap that number.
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
    expect(
      voice.said.last,
      endsWith(count == 1 ? 'There is 1 bat!' : 'There are $count bats!'),
    );
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('Goonj greets, speaks prompts, and can be muted', (tester) async {
    phone(tester);
    final voice = RecordingVoice();
    await tester.pumpWidget(EchoCaveApp(progress: Progress(), voice: voice));
    await tester.pump();
    expect(voice.said.single, contains('I am Goonj'));

    await tester.tap(find.byKey(const ValueKey('door-letters')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(voice.said.last, startsWith('Which letter does'));

    await tester.tap(find.byKey(const ValueKey('mute')));
    await tester.pump();
    expect(voice.muted, isTrue);
    final before = voice.said.length;
    await voice.say('Hello');
    expect(voice.said.length, before);
    await tester.pump(const Duration(seconds: 2));
  });
}
