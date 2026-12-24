# Echo Cave: product design

> These are the first version's notes. Version 2 (levels, unlocks, stickers,
> daily quest, Colour Splash, saved progress) is described in
> [PRODUCT_PLAN.md](PRODUCT_PLAN.md).

## The idea

Echo Cave is a dark, cosy cave that the child lights up by learning. Their
guide is **Goonj**, a small purple bat ("goonj" means "echo" in Hindi). Every
right answer gives the child a glowing crystal 💎, and the more crystals they
collect, the brighter the whole cave becomes. Progress is something they can
see, not a score they have to read.

**Who it is for:** children aged about 4 to 7, especially early learners in
India who are picking up English letters alongside Hindi.

## Principles

- **Play first.** Each chamber is a game, not a worksheet. Learning happens
  because the child wants to win the game.
- **Short sessions.** A chamber is 5 rounds, about 2 minutes. Children finish
  before they get tired, and want "one more".
- **No failure screens.** A wrong tap makes the button wobble and Goonj says
  "Almost! Look again". The child always gets there.
- **Gets harder slowly.** Every chamber starts easy and grows within the 5
  rounds (more bats, longer patterns, more shapes, longer tunes).
- **Big targets.** Buttons are at least 76 px, with bright colours and emoji,
  so pre-readers can play.
- **Goonj talks.** Goonj reads every prompt aloud, cheers right answers
  ("A for Apple!", "There are 5 bats!") and gives gentle hints on wrong ones,
  so children who can't read yet can play alone. The 🔊 button mutes Goonj.
- **Familiar world.** Mango, kite, parrot and tiger sit next to apple and ball,
  with the Hindi word shown under each picture. Goonj says "Namaste",
  "Shabash" and "Ekdum sahi".

## The five chambers

| Chamber | Skill | How it plays |
| --- | --- | --- |
| 🦇 Bat Count | Counting 1 to 10 | Bats hang in the cave. Tap each bat and it lights up with its number, then pick how many there are. Rounds go from up to 4 bats to up to 10. |
| 🔤 Letter Crystals | First letters | A picture (🥭 ?ango, आम) appears. Tap the crystal with its first letter. 3 choices at first, then 4. The full word is revealed when correct. |
| 🔮 Pattern Path | Patterns and logic | Coloured stones make a path (🔴🔵🔴🔵…). Pick what comes next. Patterns grow from AB to AAB, ABB, ABC, AABB and ABCB. |
| 🔷 Shadow Match | Shapes | Drag each shape onto its shadow on the cave wall. 2 shapes at first, then 3, then 4 (circle, square, triangle, star, heart, hexagon, moon, diamond). |
| 🎵 Echo Memory | Memory and attention | Goonj plays a tune by lighting crystals. The child echoes it back in the same order. Tunes grow from 2 to 6 notes. A wrong note replays the tune. |

## Rewards

- 💎 **Crystals:** one per right answer, shown on every screen.
- 🕯️ → ☀️ **Cave glow:** the home cave gets brighter and more crystals twinkle
  on its walls as the child's total grows.
- ⭐ **Stars:** each chamber gives 1 to 3 stars based on mistakes. The best
  result stays on the chamber's door.

## How the code is organised

- `lib/logic/rounds.dart`: pure Dart round generators and difficulty, fully
  unit tested.
- `lib/games/game_base.dart`: the shared round flow (prompts, praise, crystals,
  confetti, stars dialog). Each game only builds its play area.
- `lib/games/*.dart`: the five chambers.
- `lib/widgets/`: Goonj (drawn in code, no image assets), the cave background,
  bouncy buttons, confetti and shapes.
- `lib/state/progress.dart`: crystals and stars, shared through an
  `InheritedNotifier`.

- `lib/state/voice.dart`: Goonj's voice, using the phone's own text-to-speech
  engine through `flutter_tts` (Indian English where installed, a little
  higher and slower than normal), plus the mute button. Tests use a
  recording voice instead.

`flutter_tts` is the only package added beyond what `flutter create` set up.

## Ideas for next versions

1. **Hindi voice:** let Goonj speak Hindi prompts too, with a language switch.
2. **Save progress** between launches (`shared_preferences`).
3. **Sounds:** a real echo effect for Echo Memory and a crystal chime.
4. **Hindi mode:** Hindi varnamala in Letter Crystals and Hindi number words.
5. **Parent corner:** a simple view of which skills the child practises most.
6. **More chambers:** money with rupee coins, telling the time, opposites.
