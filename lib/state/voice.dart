import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Goonj's voice. Games call [say] for prompts, praise and hints, and the
/// child can mute it with the speaker button.
abstract class Voice extends ChangeNotifier {
  bool _muted = false;
  bool get muted => _muted;

  void toggleMute() {
    _muted = !_muted;
    if (_muted) stop();
    notifyListeners();
  }

  /// Speaks [text] aloud, replacing anything Goonj was still saying.
  /// Emoji are removed so the engine doesn't read their names.
  Future<void> say(String text) async {
    final words = speakable(text);
    if (_muted || words.isEmpty) return;
    await speak(words);
  }

  @protected
  Future<void> speak(String words);

  Future<void> stop();
}

/// Keeps letters (any script), numbers and simple punctuation.
String speakable(String text) => text
    .replaceAll(RegExp(r"[^\p{L}\p{M}\p{N}\s!?.,']", unicode: true), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// The phone's own text-to-speech engine, tuned to sound like a small,
/// cheerful bat: a little higher and a little slower than normal.
class DeviceVoice extends Voice {
  DeviceVoice() {
    _ready = _setUp();
  }

  final FlutterTts _tts = FlutterTts();
  late final Future<void> _ready;

  Future<void> _setUp() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        // Use the playback channel, so Goonj is heard even when the
        // iPhone's silent switch is on (like a video, not a ringtone).
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
        ]);
      } catch (_) {}
    }
    try {
      // Indian English first, so names like "Goonj" and "Shabash" sound
      // natural. Falls back to the engine's default if it isn't installed.
      if (await _tts.isLanguageAvailable('en-IN') == true) {
        await _tts.setLanguage('en-IN');
      }
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.35);
      await _tts.awaitSpeakCompletion(false);
    } catch (_) {
      // No speech engine on this device: the games still work silently.
    }
  }

  @override
  Future<void> speak(String words) async {
    try {
      await _ready;
      await _tts.stop();
      await _tts.speak(words);
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

/// A voice that only remembers what it would have said. Used in tests.
class RecordingVoice extends Voice {
  final List<String> said = [];

  @override
  Future<void> speak(String words) async => said.add(words);

  @override
  Future<void> stop() async {}
}

class VoiceScope extends InheritedNotifier<Voice> {
  const VoiceScope({super.key, required Voice voice, required super.child})
    : super(notifier: voice);

  static Voice of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<VoiceScope>()!.notifier!;

  static Voice read(BuildContext context) =>
      (context.getElementForInheritedWidgetOfExactType<VoiceScope>()!.widget
              as VoiceScope)
          .notifier!;
}

/// The speaker button that mutes and unmutes Goonj.
class MuteButton extends StatelessWidget {
  const MuteButton({super.key});

  @override
  Widget build(BuildContext context) {
    final voice = VoiceScope.of(context);
    return Semantics(
      button: true,
      label: voice.muted ? 'Turn Goonj\'s voice on' : 'Mute Goonj',
      child: GestureDetector(
        key: const ValueKey('mute'),
        onTap: voice.toggleMute,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0x33FFFFFF),
            shape: BoxShape.circle,
          ),
          child: Text(
            voice.muted ? '🔇' : '🔊',
            style: const TextStyle(fontSize: 20),
          ),
        ),
      ),
    );
  }
}
