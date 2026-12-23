import 'dart:convert';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/rewards.dart';
import '../logic/rounds.dart';

/// The five chambers of Echo Cave. Each one teaches one early-learning skill
/// and opens once the child has found enough crystals.
enum Chamber {
  bats(
    title: 'Bat Count',
    skill: 'Counting and adding',
    emoji: '🦇',
    color: Color(0xFF7C4DFF),
    unlockAt: 0,
  ),
  letters(
    title: 'Letter Crystals',
    skill: 'Letters and sounds',
    emoji: '🔤',
    color: Color(0xFF00B8D4),
    unlockAt: 0,
  ),
  colours(
    title: 'Colour Splash',
    skill: 'Colours',
    emoji: '🎨',
    color: Color(0xFFFFC400),
    unlockAt: 6,
  ),
  shadows(
    title: 'Shadow Match',
    skill: 'Shapes',
    emoji: '🔷',
    color: Color(0xFF00C853),
    unlockAt: 15,
  ),
  patterns(
    title: 'Pattern Path',
    skill: 'Patterns and logic',
    emoji: '🔮',
    color: Color(0xFFFF6D00),
    unlockAt: 25,
  ),
  memory(
    title: 'Echo Memory',
    skill: 'Listening and memory',
    emoji: '🎵',
    color: Color(0xFFFF4081),
    unlockAt: 40,
  );

  const Chamber({
    required this.title,
    required this.skill,
    required this.emoji,
    required this.color,
    required this.unlockAt,
  });

  final String title;
  final String skill;
  final String emoji;
  final Color color;

  /// Total crystals needed before this chamber's door opens.
  final int unlockAt;
}

/// What a finished chamber gave the child, shown on the "complete" screen.
class ChamberResult {
  const ChamberResult({
    required this.stars,
    required this.level,
    required this.levelledUp,
    this.sticker,
    this.newOutfit,
    this.unlocked = const [],
  });

  final int stars;
  final int level;
  final bool levelledUp;
  final Sticker? sticker;
  final Outfit? newOutfit;
  final List<Chamber> unlocked;
}

/// What one right answer gave the child.
class CrystalResult {
  const CrystalResult({this.questDone = false, this.sticker});

  /// True on the crystal that completes today's quest.
  final bool questDone;

  /// The bonus sticker for finishing the quest.
  final Sticker? sticker;
}

/// Everything the child has earned: crystals, levels, stars, stickers,
/// Goonj's outfit and the daily quest streak. Saved on the device after
/// every change, so nothing is lost when the app closes.
class Progress extends ChangeNotifier {
  Progress({DateTime Function()? clock, Random? random, this.onSave})
    : _clock = clock ?? DateTime.now,
      _random = random ?? Random();

  final DateTime Function() _clock;
  final Random _random;

  /// Called with the progress as JSON whenever it changes.
  final void Function(String json)? onSave;

  int _crystals = 0;
  final Map<Chamber, int> _bestStars = {};
  final Map<Chamber, int> _levels = {};
  final List<int> _stickers = []; // Indexes into [stickers], in found order.
  String _outfit = 'none';
  String _today = '';
  int _todayCrystals = 0;
  String _lastQuestDay = '';
  int _streak = 0;
  bool _welcomed = false;

  /// True once the child has seen the welcome screen.
  bool get welcomed => _welcomed;

  void markWelcomed() {
    _welcomed = true;
    _changed();
  }

  /// Clears everything, for the parent corner.
  void resetAll() {
    _crystals = 0;
    _bestStars.clear();
    _levels.clear();
    _stickers.clear();
    _outfit = 'none';
    _today = '';
    _todayCrystals = 0;
    _lastQuestDay = '';
    _streak = 0;
    _welcomed = false;
    _changed();
  }

  int get crystals => _crystals;
  int starsFor(Chamber chamber) => _bestStars[chamber] ?? 0;
  int levelFor(Chamber chamber) => _levels[chamber] ?? 1;
  int get totalStars => _bestStars.values.fold(0, (a, b) => a + b);
  List<Sticker> get collected => [for (final i in _stickers) stickers[i]];
  bool hasSticker(int index) => _stickers.contains(index);
  Outfit get outfit => outfitById(_outfit);
  bool outfitUnlocked(Outfit o) => _stickers.length >= o.stickersNeeded;

  bool isUnlocked(Chamber chamber) => _crystals >= chamber.unlockAt;

  /// How brightly the cave glows, from 0 (dark) to 1 (fully lit).
  double get caveGlow => (_crystals / 80).clamp(0.0, 1.0);

  /// Crystals found today, for the daily quest.
  int get todayCrystals => _todayKey == _today ? _todayCrystals : 0;
  bool get questDoneToday => _lastQuestDay == _todayKey;

  /// Days in a row the daily quest was finished. It stays alive until the
  /// end of the day after the last finished quest.
  int get streak {
    if (_lastQuestDay == _todayKey || _lastQuestDay == _yesterdayKey) {
      return _streak;
    }
    return 0;
  }

  String get _todayKey => _dayKey(_clock());
  String get _yesterdayKey =>
      _dayKey(_clock().subtract(const Duration(days: 1)));
  static String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  CrystalResult addCrystal() {
    final today = _todayKey;
    if (_today != today) {
      _today = today;
      _todayCrystals = 0;
    }
    _crystals++;
    _todayCrystals++;
    var result = const CrystalResult();
    if (_todayCrystals == dailyGoal && _lastQuestDay != today) {
      _streak = _lastQuestDay == _yesterdayKey ? _streak + 1 : 1;
      _lastQuestDay = today;
      result = CrystalResult(questDone: true, sticker: _findSticker());
    }
    _changed();
    return result;
  }

  /// Records a finished visit to [chamber] and hands out its rewards.
  ///
  /// [stickersBefore] is how many stickers the child had when the visit
  /// began, so an outfit unlocked by the daily quest's bonus sticker during
  /// the visit is announced too.
  ChamberResult finishChamber(
    Chamber chamber,
    int stars, {
    int? stickersBefore,
  }) {
    final lockedBefore = Chamber.values.where((c) => !isUnlocked(c)).toSet();
    final level = levelFor(chamber);
    final newLevel = nextLevel(level, stars);
    _levels[chamber] = newLevel;
    if (stars > starsFor(chamber)) _bestStars[chamber] = stars;
    final had = stickersBefore ?? _stickers.length;
    final outfitsBefore = outfits.where((o) => had >= o.stickersNeeded).length;
    final sticker = stars >= 2 ? _findSticker() : null;
    final unlockedOutfits = outfits.where(outfitUnlocked).toList();
    _changed();
    return ChamberResult(
      stars: stars,
      level: newLevel,
      levelledUp: newLevel > level,
      sticker: sticker,
      newOutfit: unlockedOutfits.length > outfitsBefore
          ? unlockedOutfits.last
          : null,
      unlocked: lockedBefore.where(isUnlocked).toList(),
    );
  }

  void wear(Outfit o) {
    if (!outfitUnlocked(o)) return;
    _outfit = o.id;
    _changed();
  }

  Sticker? _findSticker() {
    final missing = [
      for (var i = 0; i < stickers.length; i++)
        if (!_stickers.contains(i)) i,
    ];
    if (missing.isEmpty) return null;
    final i = missing[_random.nextInt(missing.length)];
    _stickers.add(i);
    return stickers[i];
  }

  void _changed() {
    notifyListeners();
    onSave?.call(jsonEncode(toJson()));
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'crystals': _crystals,
    'stars': {for (final e in _bestStars.entries) e.key.name: e.value},
    'levels': {for (final e in _levels.entries) e.key.name: e.value},
    'stickers': _stickers,
    'outfit': _outfit,
    'today': _today,
    'todayCrystals': _todayCrystals,
    'lastQuestDay': _lastQuestDay,
    'streak': _streak,
    'welcomed': _welcomed,
  };

  /// Restores saved progress. Anything missing or broken is skipped, so an
  /// old or damaged save never stops the app from opening.
  void loadJson(String? json) {
    if (json == null) return;
    try {
      final m = jsonDecode(json) as Map<String, dynamic>;
      _crystals = (m['crystals'] as num?)?.toInt() ?? 0;
      Map<Chamber, int> byChamber(Object? raw) => {
        for (final e in (raw as Map? ?? {}).entries)
          for (final c in Chamber.values)
            if (c.name == e.key) c: (e.value as num).toInt(),
      };
      _bestStars
        ..clear()
        ..addAll(byChamber(m['stars']));
      _levels
        ..clear()
        ..addAll(byChamber(m['levels']));
      _stickers
        ..clear()
        ..addAll([
          for (final i in (m['stickers'] as List? ?? []))
            if (i is num && i >= 0 && i < stickers.length) i.toInt(),
        ]);
      _outfit = m['outfit'] as String? ?? 'none';
      _today = m['today'] as String? ?? '';
      _todayCrystals = (m['todayCrystals'] as num?)?.toInt() ?? 0;
      _lastQuestDay = m['lastQuestDay'] as String? ?? '';
      _streak = (m['streak'] as num?)?.toInt() ?? 0;
      _welcomed = m['welcomed'] as bool? ?? false;
    } catch (_) {
      // Start fresh rather than crash on a bad save.
    }
    notifyListeners();
  }

  static const _prefsKey = 'echo_cave_progress';

  /// Loads progress from the device and saves it there after each change.
  static Future<Progress> fromDevice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return Progress(onSave: (json) => prefs.setString(_prefsKey, json))
        ..loadJson(prefs.getString(_prefsKey));
    } catch (_) {
      return Progress();
    }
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
