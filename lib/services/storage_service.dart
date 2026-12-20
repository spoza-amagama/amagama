import 'package:shared_preferences/shared_preferences.dart';

import '../core/asset_paths.dart';

/// Local persistence. Every key lives under one namespace so nothing can
/// clash with keys left behind by older builds.
class StorageService {
  static const _ns = 'amagama.v2';
  static const _kVoice = '$_ns.voice';
  static const _kAvatar = '$_ns.avatar';
  static String _kStars(int sentenceId) => '$_ns.stars.$sentenceId'; // latest game
  static String _kBest(int sentenceId) => '$_ns.best.$sentenceId'; // for unlocking

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Voice get voice => Voice.values.firstWhere(
        (v) => v.name == _prefs.getString(_kVoice),
        orElse: () => Voice.girl,
      );
  Future<void> setVoice(Voice v) => _prefs.setString(_kVoice, v.name);

  /// -1 means no avatar chosen yet.
  int get avatar => _prefs.getInt(_kAvatar) ?? -1;
  Future<void> setAvatar(int i) => _prefs.setInt(_kAvatar, i);

  /// Stars from the most recent game of this sentence (0 if never played).
  int stars(int sentenceId) => _prefs.getInt(_kStars(sentenceId)) ?? 0;
  bool played(int sentenceId) => _prefs.containsKey(_kStars(sentenceId));

  /// Best stars ever for this sentence (only used to keep the next unlocked).
  /// Falls back to the stored score for progress saved before best was kept.
  int best(int sentenceId) => _prefs.getInt(_kBest(sentenceId)) ?? stars(sentenceId);

  /// A replay replaces the sentence's previous score.
  Future<void> setStars(int sentenceId, int stars) async {
    // Read the best BEFORE overwriting the score: best() falls back to it.
    final previousBest = best(sentenceId);
    await _prefs.setInt(_kStars(sentenceId), stars);
    await _prefs.setInt(_kBest(sentenceId), stars > previousBest ? stars : previousBest);
  }

  Future<void> resetProgress() async {
    final keys = _prefs.getKeys().where((k) =>
        k.startsWith('$_ns.stars.') || k.startsWith('$_ns.best.') || k.startsWith('$_ns.games.'));
    for (final k in keys.toList()) {
      await _prefs.remove(k);
    }
  }
}
