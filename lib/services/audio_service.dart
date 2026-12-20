import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import '../core/asset_paths.dart';

/// All playback goes through here. One player for speech (words and
/// sentences) so clips never overlap, and one for short UI effects.
class AudioService {
  late final AudioPlayer _speech = AudioPlayer(); // created on first use
  late final AudioPlayer _fx = AudioPlayer();

  Future<void> playWord(String wordId, Voice v) => _play(_speech, AssetPaths.wordAudio(wordId, v));

  Future<void> playSentence(int sentenceId, Voice v) => _play(_speech, AssetPaths.sentenceAudio(sentenceId, v));

  /// Plays one clip (e.g. a spoken instruction) on the speech player.
  Future<void> playClip(String assetPath) => _play(_speech, assetPath);

  /// Stops any speech, including a sequence.
  Future<void> stopSpeech() async {
    _run++;
    try {
      await _speech.stop();
    } catch (e) {
      debugPrint('Audio stop failed: $e');
    }
  }

  /// Plays clips back to back on the speech player. Any other speech
  /// (a word, a sentence, another sequence) stops it. [onClip] is called
  /// with each clip's index just before it starts. Returns true if every
  /// clip got its turn, false if something else cut in.
  Future<bool> playSequence(List<String> assetPaths, {void Function(int index)? onClip}) async {
    final run = ++_run;
    for (var i = 0; i < assetPaths.length; i++) {
      final path = assetPaths[i];
      if (run != _run) return false;
      onClip?.call(i);
      final Future<void> done =
          _speech.onPlayerComplete.first.then<void>((_) {}).timeout(const Duration(seconds: 8), onTimeout: () {});
      try {
        await _speech.stop();
        await _speech.play(AssetSource(path.replaceFirst('assets/', '')));
      } catch (e) {
        debugPrint('Audio failed: $path -> $e');
        continue;
      }
      await done;
    }
    return run == _run;
  }

  int _run = 0; // bumps when new speech starts, cancelling a sequence

  Future<void> playLocked() => _play(_fx, AssetPaths.lockedSound);

  Future<void> _play(AudioPlayer p, String assetPath) async {
    if (p == _speech) _run++;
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
