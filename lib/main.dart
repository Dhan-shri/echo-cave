import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'state/progress.dart';
import 'state/voice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progress = await Progress.fromDevice();
  runApp(EchoCaveApp(progress: progress, voice: DeviceVoice()));
}

class EchoCaveApp extends StatelessWidget {
  const EchoCaveApp({super.key, required this.progress, required this.voice});

  final Progress progress;
  final Voice voice;

  @override
  Widget build(BuildContext context) {
    return VoiceScope(
      voice: voice,
      child: ProgressScope(
        progress: progress,
        child: MaterialApp(
          title: 'Echo Cave',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF7C4DFF),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF140B2E),
            textTheme: const TextTheme(
              headlineLarge: TextStyle(fontWeight: FontWeight.w800),
              headlineMedium: TextStyle(fontWeight: FontWeight.w800),
              titleLarge: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
