# Amagama v2

Offline Flutter app teaching 90 high-frequency words through 20 five-word sentences (ages 5–8).

## Run

```
flutter pub get
flutter test          # asset + quiz checks
flutter run
dart run flutter_launcher_icons && dart run flutter_native_splash:create   # optional
```

## Flow

Pick an animal (first launch) → sentence grid → **Learn** (hear the sentence, tap each word) → **Quiz** (hear a word, tap it from 4; 10 questions) → 0–3 stars. One star unlocks the next sentence.

## Where things live

| What | Path |
|---|---|
| Curriculum (single source) | `assets/data/curriculum.json` |
| Word audio | `assets/audio/words/{boy,girl}/<word>.mp3` |
| Sentence audio | `assets/audio/sentences/{boy,girl}/sNN.mp3` |
| Reward audio | `assets/audio/rewards/{regular,bronze,silver,gold}/NN.mp3` |
| Avatars (512 px) | `assets/images/avatars/avatar_NN.png` (00–16) |
| Badges | `assets/images/badges/badge_R_C.png` (not used yet) |
| All file names | `lib/core/asset_paths.dart` |

Word IDs are file-safe slugs; the display text is separate (`its` → "it's", `i` → "I").

## Code

```
lib/core/asset_paths.dart        naming convention (pure Dart)
lib/models/curriculum.dart       Word, Sentence, Curriculum
lib/services/                    curriculum loader, audio (audioplayers), storage (keys under "amagama.v2.")
lib/state/app_state.dart         settings + progress (Provider)
lib/state/quiz_session.dart      quiz rules (pure Dart, unit-tested)
lib/screens/                     home, learn, quiz, avatar, settings
```

## Known gaps

- 90 unique words, not 100 (some words repeat across sentences).
- `badge_1_1` and `badge_1_2` are the same "Game Wizard" image.
- The boy sentence clips are about 40% shorter than the girl ones. Check the pace.
