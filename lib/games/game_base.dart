import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logic/rewards.dart';
import '../logic/rounds.dart';
import '../state/progress.dart';
import '../state/voice.dart';
import '../widgets/cave_background.dart';
import '../widgets/confetti.dart';
import '../widgets/goonj.dart';

/// Rounds in one visit to a chamber. Short on purpose: young children
/// should finish a game before they get tired of it.
const roundsPerChamber = 5;

const _praise = [
  'Shabash! 🎉',
  'You did it! ⭐',
  'Ekdum sahi! 💎',
  'Brilliant! 🌟',
  'Wah, super! 🎊',
];

const _tryAgain = [
  'Oops! Try again 💜',
  'Almost! Look again 👀',
  'Hmm, one more try!',
];

/// Shared round flow for every chamber: Goonj's spoken prompt, praise and
/// gentle "try again" messages, a crystal for each right answer, confetti,
/// the daily quest, and the rewards screen at the end. A game only builds
/// its play area for the current [level] and calls [correct] or [wrong].
abstract class GameState<T extends StatefulWidget> extends State<T> {
  @protected
  final Random random = Random();

  int round = 0;
  int mistakes = 0;

  /// This chamber's level (1 to 10) for the current visit.
  late int level;

  bool _busy = false;
  bool _happy = false;
  int _burst = 0;
  String? _message;
  Sticker? _questSticker;
  bool _questDone = false;
  Voice? _voice;
  int _stickersAtStart = 0;

  Chamber get chamber;

  /// What Goonj's bubble says at the start of each round.
  String get prompt;

  /// What Goonj says aloud at the start of each round. Defaults to [prompt].
  String get spokenPrompt => prompt;

  /// Called before the first round and before each new one.
  void startRound();

  Widget buildPlay(BuildContext context);

  /// For tests: the right answer this round. A list of option keys to tap
  /// (or drag) in order, without the "option-", "shape-" or "crystal-" part.
  @visibleForTesting
  List<String> get debugAnswer;

  /// True while the game celebrates. Games should ignore taps then.
  bool get busy => _busy;

  /// Extra words Goonj says with the praise on a right answer, such as
  /// "A for Apple". Games set it just before calling [correct].
  String? praiseWords;

  @override
  void initState() {
    super.initState();
    _voice = VoiceScope.read(context);
    final progress = ProgressScope.read(context);
    level = progress.levelFor(chamber);
    _stickersAtStart = progress.collected.length;
    startRound();
    _speakPrompt();
  }

  @override
  void dispose() {
    _voice?.stop();
    super.dispose();
  }

  /// Goonj says [text] aloud (unless muted) without changing the bubble.
  void speak(String text) => _voice?.say(text);

  void _speakPrompt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _message == null) speak(spokenPrompt);
    });
  }

  /// Sets what Goonj says, for game-specific hints, and says it aloud.
  void say(String message, {bool aloud = true}) {
    setState(() => _message = message);
    if (aloud) speak(message);
  }

  /// Goes back to showing [prompt].
  void clearMessage() => setState(() => _message = null);

  Future<void> correct() async {
    if (_busy) return;
    final result = ProgressScope.read(context).addCrystal();
    if (result.questDone) {
      _questDone = true;
      _questSticker = result.sticker;
    }
    setState(() {
      _busy = true;
      _happy = true;
      _burst++;
      _message = _praise[random.nextInt(_praise.length)];
    });
    speak([_message!, ?praiseWords].join(' '));
    praiseWords = null;
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    if (round >= roundsPerChamber - 1) {
      await _finish();
      return;
    }
    setState(() {
      round++;
      _busy = false;
      _happy = false;
      _message = null;
      startRound();
    });
    _speakPrompt();
  }

  void wrong() {
    if (_busy) return;
    setState(() {
      mistakes++;
      _message = _tryAgain[random.nextInt(_tryAgain.length)];
    });
    speak(_message!);
  }

  Future<void> _finish() async {
    final stars = starsFor(mistakes);
    final progress = ProgressScope.read(context);
    final result = progress.finishChamber(
      chamber,
      stars,
      stickersBefore: _stickersAtStart,
    );
    speak(
      [
        'Chamber complete! You got $stars ${stars == 1 ? 'star' : 'stars'}!',
        if (result.levelledUp) 'Level up!',
        if (result.sticker != null) 'You found ${result.sticker!.withArticle}!',
        if (_questDone) 'Daily quest done!',
      ].join(' '),
    );
    final again = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _RewardsDialog(
        chamber: chamber,
        result: result,
        questDone: _questDone,
        questSticker: _questSticker,
      ),
    );
    if (!mounted) return;
    if (again ?? false) {
      setState(() {
        round = 0;
        mistakes = 0;
        level = result.level;
        _stickersAtStart = progress.collected.length;
        _busy = false;
        _happy = false;
        _message = null;
        _questDone = false;
        _questSticker = null;
        startRound();
      });
      _speakPrompt();
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final crystals = ProgressScope.of(context).crystals;
    return Scaffold(
      body: CaveBackground(
        tint: chamber.color,
        glow: 0.5,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Back to the cave',
                          iconSize: 28,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                chamber.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                'Level $level',
                                key: const ValueKey('level'),
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        const MuteButton(),
                        const SizedBox(width: 8),
                        CrystalCount(count: crystals),
                      ],
                    ),
                    const SizedBox(height: 12),
                    RoundDots(round: round, color: chamber.color),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => speak(_message ?? spokenPrompt),
                      child: GoonjSays(
                        message: _message ?? prompt,
                        happy: _happy,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(child: buildPlay(context)),
                  ],
                ),
              ),
              Positioned.fill(child: Confetti(burst: _burst)),
            ],
          ),
        ),
      ),
    );
  }
}

class CrystalCount extends StatelessWidget {
  const CrystalCount({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$count crystals',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '💎 $count',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class RoundDots extends StatelessWidget {
  const RoundDots({super.key, required this.round, required this.color});

  final int round;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < roundsPerChamber; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: i == round ? 28 : 14,
            height: 14,
            decoration: BoxDecoration(
              color: i <= round ? color : Colors.white24,
              borderRadius: BorderRadius.circular(7),
            ),
          ),
      ],
    );
  }
}

class _RewardsDialog extends StatelessWidget {
  const _RewardsDialog({
    required this.chamber,
    required this.result,
    required this.questDone,
    required this.questSticker,
  });

  final Chamber chamber;
  final ChamberResult result;
  final bool questDone;
  final Sticker? questSticker;

  @override
  Widget build(BuildContext context) {
    final rewards = <Widget>[
      if (result.levelledUp)
        _RewardRow('⬆️', 'Level up! Now level ${result.level}'),
      if (result.sticker != null)
        _RewardRow(
          result.sticker!.emoji,
          'New friend: ${result.sticker!.name}',
        ),
      if (questDone)
        _RewardRow(
          '🔥',
          questSticker == null
              ? 'Daily quest done!'
              : 'Daily quest done! Bonus: ${questSticker!.name} ${questSticker!.emoji}',
        ),
      if (result.newOutfit != null)
        _RewardRow(
          result.newOutfit!.emoji,
          'New outfit for Goonj: ${result.newOutfit!.name}',
        ),
      for (final c in result.unlocked) _RewardRow('🔓', '${c.title} is open!'),
    ];
    return AlertDialog(
      backgroundColor: const Color(0xFF2D1B69),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Goonj(size: 80, happy: true),
            const SizedBox(height: 8),
            Text(
              'Chamber complete!',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              List.generate(3, (i) => i < result.stars ? '⭐' : '☆').join(' '),
              style: const TextStyle(fontSize: 40),
            ),
            if (!result.levelledUp && result.stars < 3)
              const Text(
                'Get 3 stars to reach the next level!',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            const SizedBox(height: 8),
            ...rewards,
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        FilledButton.tonal(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Back to cave'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Play again'),
        ),
      ],
    );
  }
}

class _RewardRow extends StatelessWidget {
  const _RewardRow(this.emoji, this.text);

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 30)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
