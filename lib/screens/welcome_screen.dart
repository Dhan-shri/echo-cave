import 'package:material_ui/material_ui.dart';

import '../state/progress.dart';
import '../state/voice.dart';
import '../widgets/cave_background.dart';
import '../widgets/goonj.dart';

const _pages = [
  ('🦇', 'Namaste! I am Goonj, and this is my cave. It is very dark in here!'),
  (
    '💎',
    'Answer my questions to find crystals. Crystals light up the cave and open new doors.',
  ),
  (
    '🐼',
    'Find animal stickers and dress me up. Come back every day for a quest!',
  ),
];

/// Shown once, the first time the app opens. Goonj introduces the cave in
/// three short pages, each read aloud.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _page = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
  }

  void _speak() {
    if (mounted) VoiceScope.read(context).say(_pages[_page].$2);
  }

  void _next() {
    if (_page < _pages.length - 1) {
      setState(() => _page++);
      _speak();
    } else {
      ProgressScope.read(context).markWelcomed();
      VoiceScope.read(context).say("Let's play!");
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final (emoji, text) = _pages[_page];
    final last = _page == _pages.length - 1;
    return Scaffold(
      body: CaveBackground(
        glow: 0.15 + _page * 0.3,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const Goonj(size: 130, happy: true),
                const SizedBox(height: 16),
                Text(emoji, style: const TextStyle(fontSize: 56)),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    text,
                    key: ValueKey(_page),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _pages.length; i++)
                      Container(
                        margin: const EdgeInsets.all(4),
                        width: i == _page ? 24 : 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: i == _page ? Colors.white : Colors.white38,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 64,
                  child: FilledButton(
                    key: const ValueKey('welcome-next'),
                    onPressed: _next,
                    style: FilledButton.styleFrom(
                      textStyle: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(last ? "Let's play!" : 'Next'),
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
