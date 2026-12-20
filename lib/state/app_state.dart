import 'package:flutter/foundation.dart';

import '../core/asset_paths.dart';
import '../models/curriculum.dart';
import '../models/messages.dart';
import '../models/player.dart';
import '../services/audio_service.dart';
import '../services/curriculum_repository.dart';
import '../services/storage_service.dart';

/// App-wide state: curriculum, players, settings and progress.
/// Settings and progress always belong to the current player.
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

  // ---- Players ----
  List<Player> get players => _storage.players;

  /// The child playing now, or null (then the app asks "Who's playing?").
  Player? get player {
    final id = _storage.currentPlayerId;
    if (id == null) return null;
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool get hasPlayer => player != null;
  String get _id => player!.id;

  /// Why [name] can't be used, or null if it's fine. Pass [exceptId] when
  /// renaming so a player may keep their own name.
  String? nameProblem(String name, {String? exceptId}) {
    final n = name.trim();
    if (n.isEmpty) return 'Type a name';
    if (n.length > Player.maxNameLength) return 'Use ${Player.maxNameLength} letters or fewer';
    final taken = players.any((p) => p.id != exceptId && p.name.toLowerCase() == n.toLowerCase());
    return taken ? 'Someone already has that name' : null;
  }

  Future<void> addPlayer(String name, int avatar) async {
    final p = await _storage.addPlayer(name.trim(), avatar);
    await _storage.setCurrentPlayerId(p.id);
    notifyListeners();
  }

  Future<void> switchPlayer(String id) async {
    await _storage.setCurrentPlayerId(id);
    notifyListeners();
  }

  Future<void> renamePlayer(String name) async {
    await _storage.updatePlayer(player!.copyWith(name: name.trim()));
    notifyListeners();
  }

  Future<void> deletePlayer(String id) async {
    await _storage.deletePlayer(id);
    notifyListeners();
  }

  // ---- Current player's settings ----
  Voice get voice => _storage.voice(_id);
  Future<void> setVoice(Voice v) async {
    await _storage.setVoice(_id, v);
    notifyListeners();
  }

  int get avatar => player!.avatar;
  Future<void> setAvatar(int i) async {
    await _storage.updatePlayer(player!.copyWith(avatar: i));
    notifyListeners();
  }

  // ---- Current player's progress ----
  int starsFor(int sentenceId) => _storage.stars(_id, sentenceId);

  /// Sentences played at least once.
  Iterable<int> get _played =>
      curriculum.sentences.map((s) => s.id).where((s) => _storage.played(_id, s));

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
  bool isUnlocked(int sentenceId) => sentenceId == 1 || _storage.best(_id, sentenceId - 1) > 0;

  /// Records a finished game. It replaces the sentence's previous score.
  Future<void> recordQuiz(int sentenceId, int stars) async {
    await _storage.setStars(_id, sentenceId, stars);
    notifyListeners();
  }

  Future<void> resetProgress() async {
    await _storage.resetProgress(_id);
    notifyListeners();
  }

  // ---- Audio shortcuts using the current player's voice ----
  Future<void> sayWord(String wordId) => audio.playWord(wordId, voice);
  Future<void> saySentence(int id) => audio.playSentence(id, voice);
}
