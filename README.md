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

Pick an animal (first launch) → sentence grid → **Learn** (hear the sentence, tap each word) → **Quiz** (hear a word, tap it from the sentence's 5) → 0–3 stars. One star unlocks the next sentence; two open the sentence's **story**.

- **Spoken help:** every screen says what to do (`assets/data/prompts.json`), and repeats it if the child waits. Grown-ups can turn it off in Settings.
- **No-fail quiz:** a wrong card wobbles and fades and the word is said again; after two misses the right card glows. Only first taps score.
- **Adaptive practice:** each word has a strength (0–5) per player. Known words are asked once instead of twice, up to 3 weak words from earlier sentences are mixed in, and a missed word comes back at the end (unscored).
- **Stories:** the child's animal stars in a short scene for the sentence; the narrator reads it word by word, then the child reads it by tapping the words in order. Collected in the story book (book icon on Home).

## Where things live

| What | Path |
|---|---|
| Curriculum (single source) | `assets/data/curriculum.json` |
| Word audio | `assets/audio/words/{boy,girl}/<word>.mp3` |
| Sentence audio | `assets/audio/sentences/{boy,girl}/sNN.mp3` |
| Congratulation messages | `assets/data/messages.json` |
| Narrator voice | Kokoro `bf_lily` (Apache 2.0, OK to ship) via `tool/tts.py`; Mac `say` voices are personal-use only |
| Spoken instructions | `assets/data/prompts.json` → `uv run tool/make_prompt_audio.py` → `assets/audio/prompts/` |
| Story scenes (emoji) | `scene` on each sentence in `curriculum.json` |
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
