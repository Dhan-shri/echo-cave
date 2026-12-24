import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../logic/rounds.dart';
import '../state/progress.dart';
import 'game_base.dart';

const _crystalColors = [
  Color(0xFFFF5252),
  Color(0xFF40C4FF),
  Color(0xFFFFD740),
  Color(0xFF69F0AE),
  Color(0xFFE040FB),
  Color(0xFFFF9100),
];

/// Echo Memory: Goonj sings a tune by lighting up crystals. The child
/// echoes it back by tapping the crystals in the same order.
class EchoMemoryGame extends StatefulWidget {
  const EchoMemoryGame({super.key});

  @override
  State<EchoMemoryGame> createState() => _EchoMemoryGameState();
}

class _EchoMemoryGameState extends GameState<EchoMemoryGame> {
  List<int> _sequence = const [];
  int _step = 0;
  int? _lit;
  bool _playing = false;
  int _playId = 0;

  @override
  Chamber get chamber => Chamber.memory;

  @override
  String get prompt =>
      _playing ? 'Watch and listen…' : 'Your turn! Echo the tune.';

  @override
  List<String> get debugAnswer => [for (final n in _sequence) '$n'];

  @override
  void startRound() {
    _sequence = makeMemorySequence(level, round, random);
    _step = 0;
    _lit = null;
    _playing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _play());
  }

  Future<void> _play() async {
    final id = ++_playId;
    clearMessage();
    setState(() {
      _playing = true;
      _step = 0;
    });
    await Future<void>.delayed(const Duration(milliseconds: 600));
    for (final note in _sequence) {
      if (!mounted || id != _playId) return;
      await _flash(note);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (!mounted || id != _playId) return;
    setState(() => _playing = false);
    clearMessage();
    speak('Your turn! Echo the tune.');
  }

  Future<void> _flash(int crystal) async {
    setState(() => _lit = crystal);
    SystemSound.play(SystemSoundType.click);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (mounted) setState(() => _lit = null);
  }

  void _tap(int crystal) {
    if (busy || _playing) return;
    HapticFeedback.lightImpact();
    _flash(crystal);
    if (crystal != _sequence[_step]) {
      wrong();
      _playId++; // Stop any old playback before replaying.
      Future<void>.delayed(const Duration(milliseconds: 700), () {
        if (mounted && !busy) _play();
      });
      return;
    }
    _step++;
    if (_step == _sequence.length) {
      correct();
    } else {
      say('$_step of ${_sequence.length}… keep going!', aloud: false);
    }
  }

  @override
  void dispose() {
    _playId++;
    super.dispose();
  }

  @override
  Widget buildPlay(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: GridView.count(
              shrinkWrap: true,
              crossAxisCount: memoryCrystalsFor(level) > 4 ? 3 : 2,
              mainAxisSpacing: 20,
              crossAxisSpacing: 20,
              padding: const EdgeInsets.all(12),
              children: [
                for (var i = 0; i < memoryCrystalsFor(level); i++)
                  GestureDetector(
                    key: ValueKey('crystal-$i'),
                    onTap: () => _tap(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: _lit == i
                            ? _crystalColors[i]
                            : _crystalColors[i].withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(36),
                        boxShadow: _lit == i
                            ? [
                                BoxShadow(
                                  color: _crystalColors[i],
                                  blurRadius: 36,
                                  spreadRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                      child: const Center(
                        child: Text('💎', style: TextStyle(fontSize: 56)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _playing || busy ? null : _play,
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Hear it again'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
