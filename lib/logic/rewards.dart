// Things a child collects in Echo Cave.

class Sticker {
  const Sticker(this.emoji, this.name);
  final String emoji;
  final String name;

  /// "a Panda" or "an Elephant".
  String get withArticle => '${'AEIOU'.contains(name[0]) ? 'an' : 'a'} $name';
}

/// Animal friends who live deeper in the cave. One is found for every
/// chamber finished with 2 or 3 stars, and one more for each daily quest.
const stickers = <Sticker>[
  Sticker('🐼', 'Panda'),
  Sticker('🦊', 'Fox'),
  Sticker('🐨', 'Koala'),
  Sticker('🐸', 'Frog'),
  Sticker('🐵', 'Monkey'),
  Sticker('🦄', 'Unicorn'),
  Sticker('🐙', 'Octopus'),
  Sticker('🦋', 'Butterfly'),
  Sticker('🐢', 'Turtle'),
  Sticker('🐧', 'Penguin'),
  Sticker('🦒', 'Giraffe'),
  Sticker('🐳', 'Whale'),
  Sticker('🦚', 'Peacock'),
  Sticker('🐝', 'Bee'),
  Sticker('🐞', 'Ladybird'),
  Sticker('🦀', 'Crab'),
  Sticker('🐬', 'Dolphin'),
  Sticker('🦔', 'Hedgehog'),
  Sticker('🦥', 'Sloth'),
  Sticker('🦩', 'Flamingo'),
  Sticker('🐹', 'Hamster'),
  Sticker('🐰', 'Bunny'),
  Sticker('🦭', 'Seal'),
  Sticker('🐊', 'Crocodile'),
  Sticker('🐿️', 'Squirrel'),
  Sticker('🦘', 'Kangaroo'),
  Sticker('🐠', 'Clownfish'),
  Sticker('🐌', 'Snail'),
  Sticker('🐘', 'Elephant'),
  Sticker('🐅', 'Tiger'),
];

class Outfit {
  const Outfit(this.id, this.emoji, this.name, this.stickersNeeded);
  final String id;

  /// Drawn on Goonj's head. Empty for no outfit.
  final String emoji;
  final String name;
  final int stickersNeeded;
}

/// Outfits for Goonj, unlocked by collecting stickers.
const outfits = <Outfit>[
  Outfit('none', '', 'Just Goonj', 0),
  Outfit('bow', '🎀', 'Pink bow', 2),
  Outfit('cap', '🧢', 'Cricket cap', 5),
  Outfit('flower', '🌼', 'Marigold', 8),
  Outfit('tophat', '🎩', 'Magic hat', 12),
  Outfit('grad', '🎓', 'Clever cap', 16),
  Outfit('crown', '👑', 'Cave crown', 22),
];

Outfit outfitById(String id) =>
    outfits.firstWhere((o) => o.id == id, orElse: () => outfits.first);

/// Crystals needed today to finish the daily quest.
const dailyGoal = 10;
