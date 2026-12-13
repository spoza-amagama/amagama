import 'package:shared_preferences/shared_preferences.dart';

import '../core/asset_paths.dart';

/// Local persistence. Every key lives under one namespace so nothing can
/// clash with keys left behind by older builds.
class StorageService {
  static const _ns = 'amagama.v2';
  static const _kVoice = '$_ns.voice';
  static const _kAvatar = '$_ns.avatar';
  static String _kStars(int sentenceId) => '$_ns.stars.$sentenceId';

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

  Future<void> resetProgress() async {
    for (final k in _prefs.getKeys().where((k) => k.startsWith('$_ns.stars.')).toList()) {
      await _prefs.remove(k);
    }
  }
}
