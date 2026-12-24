import 'package:material_ui/material_ui.dart';

import '../logic/rewards.dart';
import '../state/progress.dart';
import '../state/voice.dart';
import '../widgets/cave_background.dart';
import '../widgets/goonj.dart';

/// The sticker book and Goonj's wardrobe. Found friends are shown in colour
/// and the rest as mystery shapes, so the child can see what is left to find.
class StickerBookScreen extends StatelessWidget {
  const StickerBookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final voice = VoiceScope.read(context);
    final count = progress.collected.length;
    return Scaffold(
      body: CaveBackground(
        glow: progress.caveGlow,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Back to the cave',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'My stickers',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    '$count/${stickers.length}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                children: [
                  for (var i = 0; i < stickers.length; i++)
                    GestureDetector(
                      onTap: () => voice.say(
                        progress.hasSticker(i)
                            ? stickers[i].name
                            : 'Who is this? Play to find out!',
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: progress.hasSticker(i)
                              ? Colors.white
                              : Colors.white10,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: FittedBox(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              progress.hasSticker(i) ? stickers[i].emoji : '❔',
                              style: const TextStyle(fontSize: 34),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                'Dress up Goonj',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Center(child: Goonj(size: 90, happy: true)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  for (final o in outfits)
                    _OutfitButton(outfit: o, progress: progress),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutfitButton extends StatelessWidget {
  const _OutfitButton({required this.outfit, required this.progress});

  final Outfit outfit;
  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final open = progress.outfitUnlocked(outfit);
    final wearing = progress.outfit.id == outfit.id;
    return Semantics(
      button: true,
      label: open ? outfit.name : '${outfit.name}, locked',
      child: GestureDetector(
        key: ValueKey('outfit-${outfit.id}'),
        onTap: () {
          if (open) {
            progress.wear(outfit);
            VoiceScope.read(context).say(outfit.name);
          } else {
            VoiceScope.read(context)
                .say('Find ${outfit.stickersNeeded} stickers to unlock this!');
          }
        },
        child: Container(
          width: 96,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: wearing ? const Color(0x55FFD740) : Colors.white10,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: wearing ? const Color(0xFFFFD740) : Colors.transparent,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Text(
                open ? (outfit.emoji.isEmpty ? '🦇' : outfit.emoji) : '🔒',
                style: const TextStyle(fontSize: 30),
              ),
              Text(
                open ? outfit.name : '${outfit.stickersNeeded} stickers',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
