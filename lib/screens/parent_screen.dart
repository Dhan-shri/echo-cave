import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../logic/rewards.dart';
import '../state/progress.dart';

/// A button that opens the parent corner only when held for 3 seconds, so a
/// young child doesn't wander in by accident.
class ParentGate extends StatefulWidget {
  const ParentGate({super.key});

  @override
  State<ParentGate> createState() => _ParentGateState();
}

class _ParentGateState extends State<ParentGate> {
  Timer? _timer;
  bool _holding = false;

  void _start() {
    setState(() => _holding = true);
    _timer = Timer(const Duration(seconds: 3), () {
      setState(() => _holding = false);
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const ParentScreen()));
    });
  }

  void _cancel() {
    _timer?.cancel();
    if (_holding) setState(() => _holding = false);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Grown-ups: hold for 3 seconds',
      child: GestureDetector(
        key: const ValueKey('parent-gate'),
        onTapDown: (_) => _start(),
        onTapUp: (_) => _cancel(),
        onTapCancel: _cancel,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _holding ? Colors.white24 : Colors.white10,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Text(
            _holding ? 'Keep holding…' : 'Grown-ups',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

/// For parents: what the child has practised and how far they have got.
class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = ProgressScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('For grown-ups')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${p.crystals} crystals · ${p.collected.length}/${stickers.length} '
            'stickers · ${p.streak} day streak',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          const Text(
            'Each skill has a level from 1 to 10. Three stars in a visit '
            'moves it up; fewer stars keeps practising at the same step.',
          ),
          const SizedBox(height: 12),
          for (final c in Chamber.values)
            ListTile(
              leading: Text(c.emoji, style: const TextStyle(fontSize: 28)),
              title: Text(c.skill),
              subtitle: Text(
                p.isUnlocked(c)
                    ? '${c.title} · best ${p.starsFor(c)} of 3 stars'
                    : '${c.title} · opens at ${c.unlockAt} crystals',
              ),
              trailing: Text(
                'Level ${p.levelFor(c)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: () async {
              final yes = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Start over?'),
                  content: const Text(
                    'This removes all crystals, levels, stickers and the '
                    'streak on this device.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Start over'),
                    ),
                  ],
                ),
              );
              if (yes ?? false) p.resetAll();
            },
            child: const Text('Start over'),
          ),
        ],
      ),
    );
  }
}
