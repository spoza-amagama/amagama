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
  Map<String, String> _messageAudio = const {};
  bool ready = false;

  Future<void> init() async {
    await _storage.init();
    curriculum = await _repo.load();
    messages = await _repo.loadMessages();
    _messageAudio = await _repo.loadMessageAudio();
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

  /// Sentences played at least once.
  Iterable<int> get _played =>
      curriculum.sentences.map((s) => s.id).where(_storage.played);

  /// Total of each played sentence's latest score. A replay replaces the
  /// earlier score: 2 + 2 + 1 = 5, replay the third for 3 → 2 + 2 + 3 = 7.
  int get totalStars => _played.fold(0, (sum, id) => sum + starsFor(id));

  /// Stars that could have been won: 3 for each sentence played.
  int get possibleStars => _played.length * 3;

  /// The spoken clip for a message, or null if it has none.
  String? messageClip(String text) {
    final file = _messageAudio[text];
    return file == null ? null : AssetPaths.messageAudio(file);
  }

  /// A congratulation line for the stars just earned.
  String congratulate(int stars) =>
      messages.pick(stars: stars, total: totalStars, max: possibleStars);

  /// Sentence 1 is always open; each next one opens once the one before
  /// has ever earned a star (a worse replay never locks it again).
  bool isUnlocked(int sentenceId) => sentenceId == 1 || _storage.best(sentenceId - 1) > 0;

  /// Records a finished game. It replaces the sentence's previous score.
  Future<void> recordQuiz(int sentenceId, int stars) async {
    await _storage.setStars(sentenceId, stars);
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
