import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/asset_paths.dart';

/// All playback goes through here. One player for speech (words and
/// sentences) so clips never overlap, and one for short UI effects.
class AudioService {
  final AudioPlayer _speech = AudioPlayer();
  final AudioPlayer _fx = AudioPlayer();

  Future<void> playWord(String wordId, Voice v) => _play(_speech, AssetPaths.wordAudio(wordId, v));

  Future<void> playSentence(int sentenceId, Voice v) =>
      _play(_speech, AssetPaths.sentenceAudio(sentenceId, v));

  Future<void> playTap() => _play(_fx, AssetPaths.tapSound);

  Future<void> playLocked() => _play(_fx, AssetPaths.lockedSound);

  Future<void> _play(AudioPlayer p, String assetPath) async {
    try {
      await p.stop();
      // AssetSource paths are relative to "assets/".
      await p.play(AssetSource(assetPath.replaceFirst('assets/', '')));
    } catch (e) {
      debugPrint('Audio failed: $assetPath -> $e');
    }
  }

  Future<void> dispose() async {
    await _speech.dispose();
    await _fx.dispose();
  }
}
