import 'package:flutter/foundation.dart';

import '../core/asset_paths.dart';
import '../models/curriculum.dart';
import '../models/messages.dart';
import '../services/audio_service.dart';
import '../services/curriculum_repository.dart';
import '../services/storage_service.dart';

/// App-wide state: curriculum, settings and progress.
class AppState extends ChangeNotifier {
  AppState({
    CurriculumRepository? repo,
    StorageService? storage,
    AudioService? audio,
  })  : _repo = repo ?? CurriculumRepository(),
        _storage = storage ?? StorageService(),
        audio = audio ?? AudioService();

  final CurriculumRepository _repo;
  final StorageService _storage;
  final AudioService audio;

  late Curriculum curriculum;
  late MessageLibrary messages;
  bool ready = false;

  Future<void> init() async {
    await _storage.init();
    curriculum = await _repo.load();
    messages = await _repo.loadMessages();
    ready = true;
    notifyListeners();
  }

  // ---- Settings ----
  Voice get voice => _storage.voice;
  Future<void> setVoice(Voice v) async {
    await _storage.setVoice(v);
    notifyListeners();
  }

  int get avatar => _storage.avatar;
  bool get hasAvatar => avatar >= 0;
  Future<void> setAvatar(int i) async {
    await _storage.setAvatar(i);
    notifyListeners();
  }

  // ---- Progress ----
  int starsFor(int sentenceId) => _storage.stars(sentenceId);

  /// Stars from every game played, replays included.
  int get totalStars => _storage.gameStars;

  /// Stars that could have been won: 3 for every game played.
  int get possibleStars => _storage.gamesPlayed * 3;

  /// A congratulation line for the stars just earned.
  String congratulate(int stars) =>
      messages.pick(stars: stars, total: totalStars, max: possibleStars);

  /// Sentence 1 is always open; each next one opens after earning ≥1 star.
  bool isUnlocked(int sentenceId) => sentenceId == 1 || starsFor(sentenceId - 1) > 0;

  /// Adds the game to the running total, and keeps the sentence's best
  /// score (which unlocks the next sentence and shows on its tile).
  Future<void> recordQuiz(int sentenceId, int stars) async {
    await _storage.addGame(stars);
    if (stars > starsFor(sentenceId)) await _storage.setStars(sentenceId, stars);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    await _storage.resetProgress();
    notifyListeners();
  }

  // ---- Audio shortcuts using the chosen voice ----
  Future<void> sayWord(String wordId) => audio.playWord(wordId, voice);
  Future<void> saySentence(int id) => audio.playSentence(id, voice);
}
