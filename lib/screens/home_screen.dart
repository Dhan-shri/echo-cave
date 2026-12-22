import 'package:material_ui/material_ui.dart';

import '../games/bat_count.dart';
import '../games/colour_splash.dart';
import '../games/echo_memory.dart';
import '../games/game_base.dart';
import '../games/letter_crystals.dart';
import '../games/pattern_path.dart';
import '../games/shadow_match.dart';
import '../logic/rewards.dart';
import '../state/progress.dart';
import '../state/voice.dart';
import '../widgets/cave_background.dart';
import '../widgets/goonj.dart';
import 'parent_screen.dart';
import 'sticker_book_screen.dart';
import 'welcome_screen.dart';

Widget gameFor(Chamber chamber) => switch (chamber) {
  Chamber.bats => const BatCountGame(),
  Chamber.letters => const LetterCrystalsGame(),
  Chamber.colours => const ColourSplashGame(),
  Chamber.shadows => const ShadowMatchGame(),
  Chamber.patterns => const PatternPathGame(),
  Chamber.memory => const EchoMemoryGame(),
};

/// The cave map. Goonj welcomes the child, the daily quest and streak sit at
/// the top, and each glowing doorway leads to a chamber. Doors open one by
/// one as the child finds crystals.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _hint;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final progress = ProgressScope.read(context);
      if (!progress.welcomed) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()));
      } else {
        _speakGreeting();
      }
    });
  }

  void _speakGreeting() =>
      VoiceScope.read(context).say(_greeting(ProgressScope.read(context)));

  String _greeting(Progress p) {
    if (_hint != null) return _hint!;
    if (p.crystals == 0) return 'Namaste! I am Goonj. Let us light up my cave!';
    if (p.questDoneToday) return 'Quest done today! You are a star!';
    final next = Chamber.values.where((c) => !p.isUnlocked(c)).firstOrNull;
    if (next != null && next.unlockAt - p.crystals <= 5) {
      return 'A new door is almost open! Keep finding crystals!';
    }
    if (p.crystals < 40) return 'Pick a chamber and find more crystals!';
    return 'You are a cave explorer superstar! 🌟';
  }

  Future<void> _open(Chamber chamber) async {
    final progress = ProgressScope.read(context);
    final voice = VoiceScope.read(context);
    if (!progress.isUnlocked(chamber)) {
      final more = chamber.unlockAt - progress.crystals;
      setState(() {
        _hint =
            'Find $more more ${more == 1 ? 'crystal' : 'crystals'} '
            'to open this door!';
      });
      voice.say(_hint!);
      return;
    }
    setState(() => _hint = null);
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => gameFor(chamber)));
    if (mounted) _speakGreeting();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final wide = MediaQuery.sizeOf(context).width > 600;
    return Scaffold(
      body: CaveBackground(
        glow: progress.caveGlow,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Echo Cave',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        if (progress.streak > 0) ...[
                          _Chip('🔥 ${progress.streak}'),
                          const SizedBox(width: 8),
                        ],
                        const MuteButton(),
                        const SizedBox(width: 8),
                        CrystalCount(count: progress.crystals),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _QuestCard(progress: progress),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _speakGreeting,
                      child: GoonjSays(message: _greeting(progress)),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid.count(
                  crossAxisCount: wide ? 3 : 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.92,
                  children: [
                    for (final chamber in Chamber.values)
                      _ChamberDoor(
                        chamber: chamber,
                        progress: progress,
                        onTap: () => _open(chamber),
                      ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          key: const ValueKey('stickers'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 56),
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const StickerBookScreen(),
                            ),
                          ),
                          icon: const Text(
                            '📒',
                            style: TextStyle(fontSize: 22),
                          ),
                          label: Text(
                            'Stickers ${progress.collected.length}/'
                            '${stickers.length}',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const ParentGate(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.black26,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
    ),
  );
}

class _QuestCard extends StatelessWidget {
  const _QuestCard({required this.progress});

  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final done = progress.questDoneToday;
    final have = progress.todayCrystals.clamp(0, dailyGoal);
    return Container(
      key: const ValueKey('quest'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: done ? const Color(0xFFFFD740) : Colors.white24,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Text(done ? '🏆' : '🗺️', style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  done
                      ? 'Daily quest done! Come back tomorrow'
                      : 'Daily quest: find $dailyGoal crystals',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: have / dailyGoal,
                    minHeight: 10,
                    backgroundColor: Colors.white12,
                    color: const Color(0xFFFFD740),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$have/$dailyGoal',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _ChamberDoor extends StatelessWidget {
  const _ChamberDoor({
    required this.chamber,
    required this.progress,
    required this.onTap,
  });

  final Chamber chamber;
  final Progress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final open = progress.isUnlocked(chamber);
    final stars = progress.starsFor(chamber);
    final colour = open ? chamber.color : Colors.white38;
    return Semantics(
      button: true,
      label: open
          ? '${chamber.title}, level ${progress.levelFor(chamber)}'
          : '${chamber.title}, locked',
      child: Material(
        color: colour.withValues(alpha: open ? 0.25 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(80),
            bottom: Radius.circular(24),
          ),
          side: BorderSide(color: colour, width: 3),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('door-${chamber.name}'),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    open ? chamber.emoji : '🔒',
                    style: const TextStyle(fontSize: 50),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    chamber.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(color: open ? null : Colors.white60),
                  ),
                  Text(
                    open ? chamber.skill : 'Opens at ${chamber.unlockAt} 💎',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  if (open)
                    Text(
                      'Level ${progress.levelFor(chamber)}  '
                      '${List.generate(3, (i) => i < stars ? '⭐' : '☆').join()}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
