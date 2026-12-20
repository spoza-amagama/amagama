import 'package:shared_preferences/shared_preferences.dart';

import '../core/asset_paths.dart';

/// Local persistence. Every key lives under one namespace so nothing can
/// clash with keys left behind by older builds.
class StorageService {
  static const _ns = 'amagama.v2';
  static const _kVoice = '$_ns.voice';
  static const _kAvatar = '$_ns.avatar';
  static String _kStars(int sentenceId) => '$_ns.stars.$sentenceId';
  static const _kGames = '$_ns.games.played';
  static const _kGameStars = '$_ns.games.stars';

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

  int stars(int sentenceId) => _prefs.getInt(_kStars(sentenceId)) ?? 0;
  Future<void> setStars(int sentenceId, int stars) => _prefs.setInt(_kStars(sentenceId), stars);

  /// Every finished game counts, replays included.
  int get gamesPlayed => _prefs.getInt(_kGames) ?? 0;
  int get gameStars => _prefs.getInt(_kGameStars) ?? 0;
  Future<void> addGame(int stars) async {
    await _prefs.setInt(_kGames, gamesPlayed + 1);
    await _prefs.setInt(_kGameStars, gameStars + stars);
  }

  Future<void> resetProgress() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith('$_ns.stars.') || k.startsWith('$_ns.games.'));
    for (final k in keys.toList()) {
      await _prefs.remove(k);
    }
  }
}
