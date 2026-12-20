import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/asset_paths.dart';
import '../models/player.dart';

/// Local persistence. Every key lives under one namespace so nothing can
/// clash with keys left behind by older builds.
///
/// Players:   amagama.v2.players         (JSON list of players)
///            amagama.v2.currentPlayer   (id)
/// Per player amagama.v2.p.<id>.voice
///            amagama.v2.p.<id>.stars.<sentence>   latest game
///            amagama.v2.p.<id>.best.<sentence>    best ever (for unlocking and stories)
///            amagama.v2.p.<id>.word.<wordId>      how well the word is known (0–5)
///            amagama.v2.p.<id>.spokenHelp         spoken instructions on/off
class StorageService {
  static const _ns = 'amagama.v2';
  static const _kPlayers = '$_ns.players';
  static const _kCurrent = '$_ns.currentPlayer';

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _migrateSinglePlayer();
  }

  // ---------------------------------------------------------------- players

  List<Player> get players {
    final raw = _prefs.getString(_kPlayers);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).map((j) => Player.fromJson(j as Map<String, dynamic>)).toList();
  }

  Future<void> _savePlayers(List<Player> list) =>
      _prefs.setString(_kPlayers, jsonEncode(list.map((p) => p.toJson()).toList()));

  String? get currentPlayerId => _prefs.getString(_kCurrent);
  Future<void> setCurrentPlayerId(String? id) async {
    if (id == null) {
      await _prefs.remove(_kCurrent);
    } else {
      await _prefs.setString(_kCurrent, id);
    }
  }

  Future<Player> addPlayer(String name, int avatar) async {
    final p = Player(id: DateTime.now().microsecondsSinceEpoch.toString(), name: name, avatar: avatar);
    await _savePlayers([...players, p]);
    return p;
  }

  Future<void> updatePlayer(Player p) => _savePlayers([for (final x in players) x.id == p.id ? p : x]);

  /// Removes the player and everything saved for them.
  Future<void> deletePlayer(String id) async {
    await _savePlayers(players.where((p) => p.id != id).toList());
    for (final k in _prefs.getKeys().where((k) => k.startsWith(_p(id))).toList()) {
      await _prefs.remove(k);
    }
    if (currentPlayerId == id) await setCurrentPlayerId(null);
  }

  // ------------------------------------------------------ per-player data

  static String _p(String id) => '$_ns.p.$id.';

  Voice voice(String id) => Voice.values.firstWhere(
        (v) => v.name == _prefs.getString('${_p(id)}voice'),
        orElse: () => Voice.girl,
      );
  Future<void> setVoice(String id, Voice v) => _prefs.setString('${_p(id)}voice', v.name);

  bool spokenHelp(String id) => _prefs.getBool('${_p(id)}spokenHelp') ?? true;
  Future<void> setSpokenHelp(String id, bool on) => _prefs.setBool('${_p(id)}spokenHelp', on);

  /// Word id -> strength, for every word this player has been quizzed on.
  Map<String, int> wordStrengths(String id) {
    final prefix = '${_p(id)}word.';
    return {
      for (final k in _prefs.getKeys().where((k) => k.startsWith(prefix)))
        k.substring(prefix.length): _prefs.getInt(k) ?? 0,
    };
  }

  Future<void> setWordStrength(String id, String wordId, int strength) =>
      _prefs.setInt('${_p(id)}word.$wordId', strength);

  /// Stars from the most recent game of this sentence (0 if never played).
  int stars(String id, int sentenceId) => _prefs.getInt('${_p(id)}stars.$sentenceId') ?? 0;
  bool played(String id, int sentenceId) => _prefs.containsKey('${_p(id)}stars.$sentenceId');

  /// Best stars ever for this sentence (only used to keep the next unlocked).
  int best(String id, int sentenceId) => _prefs.getInt('${_p(id)}best.$sentenceId') ?? stars(id, sentenceId);

  /// A replay replaces the sentence's previous score.
  Future<void> setStars(String id, int sentenceId, int stars) async {
    // Read the best BEFORE overwriting the score: best() falls back to it.
    final previousBest = best(id, sentenceId);
    await _prefs.setInt('${_p(id)}stars.$sentenceId', stars);
    await _prefs.setInt('${_p(id)}best.$sentenceId', stars > previousBest ? stars : previousBest);
  }

  Future<void> resetProgress(String id) async {
    final keys = _prefs.getKeys().where(
        (k) => k.startsWith('${_p(id)}stars.') || k.startsWith('${_p(id)}best.') || k.startsWith('${_p(id)}word.'));
    for (final k in keys.toList()) {
      await _prefs.remove(k);
    }
  }

  // -------------------------------------------------------------- migration

  /// Builds before multi-user saved one child's animal, voice and stars
  /// without a name. Keep them as a player called "Player 1" (renamable).
  Future<void> _migrateSinglePlayer() async {
    if (_prefs.containsKey(_kPlayers)) return;
    final legacy = _prefs
        .getKeys()
        .where((k) =>
            k == '$_ns.avatar' ||
            k == '$_ns.voice' ||
            k.startsWith('$_ns.stars.') ||
            k.startsWith('$_ns.best.') ||
            k.startsWith('$_ns.games.'))
        .toList();
    if (legacy.isEmpty) return;

    final avatar = _prefs.getInt('$_ns.avatar') ?? 0;
    final p = await addPlayer('Player 1', avatar < 0 ? 0 : avatar);
    final voice = _prefs.getString('$_ns.voice');
    if (voice != null) await _prefs.setString('${_p(p.id)}voice', voice);
    for (final k in legacy) {
      for (final part in ['stars.', 'best.']) {
        if (k.startsWith('$_ns.$part')) {
          await _prefs.setInt('${_p(p.id)}$part${k.substring('$_ns.$part'.length)}', _prefs.getInt(k) ?? 0);
        }
      }
      await _prefs.remove(k);
    }
    await setCurrentPlayerId(p.id);
  }
}
