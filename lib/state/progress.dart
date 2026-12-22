import 'package:flutter/widgets.dart';

/// The five chambers of Echo Cave. Each one teaches one early-learning skill.
enum Chamber {
  bats(
    title: 'Bat Count',
    skill: 'Counting 1 to 10',
    emoji: '🦇',
    color: Color(0xFF7C4DFF),
  ),
  letters(
    title: 'Letter Crystals',
    skill: 'First letters and sounds',
    emoji: '🔤',
    color: Color(0xFF00B8D4),
  ),
  patterns(
    title: 'Pattern Path',
    skill: 'Patterns and logic',
    emoji: '🔮',
    color: Color(0xFFFF6D00),
  ),
  shadows(
    title: 'Shadow Match',
    skill: 'Shapes',
    emoji: '🔷',
    color: Color(0xFF00C853),
  ),
  memory(
    title: 'Echo Memory',
    skill: 'Listening and memory',
    emoji: '🎵',
    color: Color(0xFFFF4081),
  );

  const Chamber({
    required this.title,
    required this.skill,
    required this.emoji,
    required this.color,
  });

  final String title;
  final String skill;
  final String emoji;
  final Color color;
}

/// Crystals collected and the best stars earned in each chamber.
///
/// Every correct answer gives one crystal. Crystals light up the cave on the
/// home screen, so the child can see their learning grow.
class Progress extends ChangeNotifier {
  int _crystals = 0;
  final Map<Chamber, int> _bestStars = {};

  int get crystals => _crystals;
  int starsFor(Chamber chamber) => _bestStars[chamber] ?? 0;
  int get totalStars => _bestStars.values.fold(0, (a, b) => a + b);

  /// How brightly the cave glows, from 0 (dark) to 1 (fully lit).
  double get caveGlow => (_crystals / 60).clamp(0.0, 1.0);

  void addCrystal() {
    _crystals++;
    notifyListeners();
  }

  void finishChamber(Chamber chamber, int stars) {
    if (stars > starsFor(chamber)) {
      _bestStars[chamber] = stars;
    }
    notifyListeners();
  }
}

/// Makes [Progress] available to every screen below it.
class ProgressScope extends InheritedNotifier<Progress> {
  const ProgressScope({
    super.key,
    required Progress progress,
    required super.child,
  }) : super(notifier: progress);

  static Progress of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProgressScope>();
    assert(scope != null, 'No ProgressScope above this widget.');
    return scope!.notifier!;
  }

  /// Reads progress without rebuilding when it changes.
  static Progress read(BuildContext context) {
    final element = context
        .getElementForInheritedWidgetOfExactType<ProgressScope>();
    return (element!.widget as ProgressScope).notifier!;
  }
}
