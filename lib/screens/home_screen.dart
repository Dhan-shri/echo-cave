import 'package:material_ui/material_ui.dart';

import '../games/bat_count.dart';
import '../games/echo_memory.dart';
import '../games/game_base.dart';
import '../games/letter_crystals.dart';
import '../games/pattern_path.dart';
import '../games/shadow_match.dart';
import '../state/progress.dart';
import '../state/voice.dart';
import '../widgets/cave_background.dart';
import '../widgets/goonj.dart';

Widget gameFor(Chamber chamber) {
  switch (chamber) {
    case Chamber.bats:
      return const BatCountGame();
    case Chamber.letters:
      return const LetterCrystalsGame();
    case Chamber.patterns:
      return const PatternPathGame();
    case Chamber.shadows:
      return const ShadowMatchGame();
    case Chamber.memory:
      return const EchoMemoryGame();
  }
}

/// The cave itself. Goonj welcomes the child and each glowing doorway leads
/// to a chamber with a game. Collected crystals make the cave brighter.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      VoiceScope.read(context)
          .say(_greeting(ProgressScope.read(context).crystals));
    });
  }

  String _greeting(int crystals) {
    if (crystals == 0) return 'Namaste! I am Goonj. Let us light up my cave!';
    if (crystals < 15) return 'The cave is getting brighter! Pick a chamber.';
    if (crystals < 40) return 'Wow, look at all the crystals you found!';
    return 'You are a cave explorer superstar! 🌟';
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return Scaffold(
      body: CaveBackground(
        glow: progress.caveGlow,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Echo Cave',
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                    ),
                    const MuteButton(),
                    const SizedBox(width: 8),
                    CrystalCount(count: progress.crystals),
                  ],
                ),
                const SizedBox(height: 8),
                _GlowMeter(value: progress.caveGlow),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () =>
                      VoiceScope.read(context)
                          .say(_greeting(progress.crystals)),
                  child: GoonjSays(message: _greeting(progress.crystals)),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: MediaQuery.sizeOf(context).width > 600
                        ? 3
                        : 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.95,
                    children: [
                      for (final chamber in Chamber.values)
                        _ChamberDoor(
                          chamber: chamber,
                          stars: progress.starsFor(chamber),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowMeter extends StatelessWidget {
  const _GlowMeter({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('🕯️', style: TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value,
              minHeight: 12,
              backgroundColor: Colors.white12,
              color: const Color(0xFFFFD740),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Text('☀️', style: TextStyle(fontSize: 20)),
      ],
    );
  }
}

class _ChamberDoor extends StatelessWidget {
  const _ChamberDoor({required this.chamber, required this.stars});

  final Chamber chamber;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: chamber.color.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(80),
          bottom: Radius.circular(24),
        ),
        side: BorderSide(color: chamber.color, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('door-${chamber.name}'),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => gameFor(chamber))),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(chamber.emoji, style: const TextStyle(fontSize: 52)),
                const SizedBox(height: 8),
                Text(
                  chamber.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  chamber.skill,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Text(
                  List.generate(3, (i) => i < stars ? '⭐' : '☆').join(),
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
