# Echo Cave 🦇💎

A Flutter app where young children (about 4 to 7) learn by playing. Goonj the
friendly bat guides them through five cave chambers, and every right answer
earns a crystal that lights up the cave. Goonj speaks every prompt and
cheer aloud, so children who can't read yet can play too (🔊 mutes it).

| Chamber | What children practise |
| --- | --- |
| 🦇 Bat Count | Counting, adding and take-away |
| 🔤 Letter Crystals | Letters, sounds and words, with Hindi hints |
| 🎨 Colour Splash | Colour names and mixing |
| 🔷 Shadow Match | Shapes, by drag and drop |
| 🔮 Pattern Path | Colour and number patterns |
| 🎵 Echo Memory | Memory and attention |

Each chamber has its own level (1 to 10) that rises with 3-star visits and
brings new question types. Chambers unlock as the cave fills with crystals.
Children collect 30 animal stickers, dress Goonj in 7 outfits, and keep a
daily quest streak. Progress is saved on the device and the app works
offline. A parent corner (hold "Grown-ups" for 3 seconds) shows each
skill's level.

- Publishing on Google Play: [docs/play-store/RELEASE_CHECKLIST.md](docs/play-store/RELEASE_CHECKLIST.md)
- Why there's no server yet: [docs/BACKEND.md](docs/BACKEND.md)
- Privacy policy: [docs/privacy-policy.md](docs/privacy-policy.md)
- Product plan for this version: [docs/PRODUCT_PLAN.md](docs/PRODUCT_PLAN.md)
- First design notes: [docs/PRODUCT.md](docs/PRODUCT.md)

## Run it

```sh
flutter pub get
flutter test tool/store_art_test.dart   # redraw the icon and Play graphics
flutter run          # Android, iOS, or add -d chrome for the web
flutter test         # logic and widget tests
```

Built with Flutter 3.50 (stable).
