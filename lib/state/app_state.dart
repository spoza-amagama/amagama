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

  int get maxStars => curriculum.sentences.length * 3;

  /// A congratulation line for the stars just earned.
  String congratulate(int stars) =>
      messages.pick(stars: stars, total: totalStars, max: maxStars);

  int get totalStars => curriculum.sentences.fold(0, (sum, s) => sum + starsFor(s.id));

  /// Sentence 1 is always open; each next one opens after earning ≥1 star.
  bool isUnlocked(int sentenceId) => sentenceId == 1 || starsFor(sentenceId - 1) > 0;

  /// Keeps the best result. Returns true if it improved.
  Future<bool> recordQuiz(int sentenceId, int stars) async {
    if (stars <= starsFor(sentenceId)) return false;
    await _storage.setStars(sentenceId, stars);
    notifyListeners();
    return true;
  }

  Future<void> resetProgress() async {
    await _storage.resetProgress();
    notifyListeners();
  }

  // ---- Audio shortcuts using the chosen voice ----
  Future<void> sayWord(String wordId) => audio.playWord(wordId, voice);
  Future<void> saySentence(int id) => audio.playSentence(id, voice);
}
