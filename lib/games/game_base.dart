import 'dart:math';

import 'package:material_ui/material_ui.dart';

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

/// Shared round flow for every chamber: Goonj's prompt, praise and gentle
/// "try again" messages, a crystal for each right answer, confetti, and the
/// stars screen at the end. A game only builds its play area and calls
/// [correct] or [wrong].
abstract class GameState<T extends StatefulWidget> extends State<T> {
  @protected
  final Random random = Random();

  int round = 0;
  int mistakes = 0;
  bool _busy = false;
  bool _happy = false;
  int _burst = 0;
  String? _message;

  Chamber get chamber;

  /// What Goonj says at the start of each round.
  String get prompt;

  /// What Goonj says aloud at the start of each round. Defaults to [prompt].
  String get spokenPrompt => prompt;

  /// Called before the first round and before each new one.
  void startRound();

  Widget buildPlay(BuildContext context);

  /// True while the game celebrates. Games should ignore taps then.
  bool get busy => _busy;

  @override
  void initState() {
    super.initState();
    startRound();
    _speakPrompt();
  }

  @override
  void dispose() {
    _voice?.stop();
    super.dispose();
  }

  Voice? _voice;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _voice = VoiceScope.read(context);
  }

  /// Goonj says [text] aloud (unless muted) without changing the bubble.
  void speak(String text) => _voice?.say(text);

  /// Reads out the current round's prompt once the frame is built, so games
  /// whose prompt depends on round state get the right words.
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
    ProgressScope.read(context).addCrystal();
    setState(() {
      _busy = true;
      _happy = true;
      _burst++;
      _message = _praise[random.nextInt(_praise.length)];
    });
    speak([_message!, ?praiseWords].join(' '));
    praiseWords = null;
    await Future<void>.delayed(const Duration(milliseconds: 1300));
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

  /// Extra words Goonj says with the praise on a right answer, such as
  /// "A for Apple". Games set it just before calling [correct].
  String? praiseWords;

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
    speak('Chamber complete! You got $stars stars!');
    ProgressScope.read(context).finishChamber(chamber, stars);
    final again = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          _ChamberCompleteDialog(chamber: chamber, stars: stars),
    );
    if (!mounted) return;
    if (again ?? false) {
      setState(() {
        round = 0;
        mistakes = 0;
        _busy = false;
        _happy = false;
        _message = null;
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
                          child: Text(
                            chamber.title,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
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
                    GoonjSays(message: _message ?? prompt, happy: _happy),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black26,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '💎 $count',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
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

class _ChamberCompleteDialog extends StatelessWidget {
  const _ChamberCompleteDialog({required this.chamber, required this.stars});

  final Chamber chamber;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2D1B69),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Goonj(size: 80, happy: true),
          const SizedBox(height: 8),
          Text(
            'Chamber complete!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(
            List.generate(3, (i) => i < stars ? '⭐' : '☆').join(' '),
            style: const TextStyle(fontSize: 40),
          ),
          const SizedBox(height: 8),
          Text(
            'You practised ${chamber.skill.toLowerCase()}.',
            textAlign: TextAlign.center,
          ),
        ],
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
