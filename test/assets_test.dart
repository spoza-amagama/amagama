// Fails the build if any file the app expects is missing, or if stray
// audio files exist that the curriculum doesn't use.
import 'dart:convert';
import 'dart:io';

import 'package:amagama/core/asset_paths.dart';
import 'package:amagama/models/curriculum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final curriculum = Curriculum.fromJson(
    jsonDecode(File(AssetPaths.curriculum).readAsStringSync()) as Map<String, dynamic>,
  );

  void expectExists(String path) =>
      expect(File(path).existsSync(), isTrue, reason: 'Missing asset: $path');

  test('curriculum shape: 20 sentences, 90 unique words, all referenced', () {
    expect(curriculum.sentences.length, 20);
    expect(curriculum.words.length, 90);
    for (final s in curriculum.sentences) {
      for (final id in s.wordIds) {
        expect(curriculum.words.containsKey(id), isTrue, reason: 'Sentence ${s.id} uses unknown word "$id"');
      }
    }
  });

  test('every word and sentence has audio in both voices', () {
    for (final v in Voice.values) {
      for (final w in curriculum.words.values) {
        expectExists(AssetPaths.wordAudio(w.id, v));
      }
      for (final s in curriculum.sentences) {
        expectExists(AssetPaths.sentenceAudio(s.id, v));
      }
    }
  });

  test('no stray word audio', () {
    for (final v in Voice.values) {
      final files = Directory('assets/audio/words/${v.name}')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last.replaceAll('.mp3', ''));
      for (final f in files) {
        expect(curriculum.words.containsKey(f), isTrue, reason: 'Unused audio: ${v.name}/$f.mp3');
      }
    }
  });

  test('avatars, badges, rewards, UI sounds and logo exist', () {
    for (var i = 0; i < AssetPaths.avatarCount; i++) {
      expectExists(AssetPaths.avatar(i));
    }
    for (final b in AssetPaths.badgeFiles) {
      expectExists(AssetPaths.badge(b));
    }
    AssetPaths.rewardClipCount.forEach((tier, count) {
      for (var n = 1; n <= count; n++) {
        expectExists(AssetPaths.rewardAudio(tier, n));
      }
    });
    expectExists(AssetPaths.tapSound);
    expectExists(AssetPaths.lockedSound);
    expectExists(AssetPaths.logo);
  });
}
