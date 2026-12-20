import 'dart:convert';
import 'dart:io';

import 'package:amagama/core/asset_paths.dart';
import 'package:amagama/models/prompts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final prompts =
      Map<String, String>.from(jsonDecode(File(AssetPaths.prompts).readAsStringSync()) as Map<String, dynamic>);

  test('prompts.json has wording for every prompt, and nothing extra', () {
    expect(prompts.keys.toSet(), Prompt.values.map((p) => p.name).toSet());
    for (final e in prompts.entries) {
      expect(e.value.trim(), isNotEmpty, reason: 'Empty prompt: ${e.key}');
    }
  });

  test('every prompt has a clip of its current wording (run uv run tool/make_prompt_audio.py)', () {
    final clips = Map<String, String>.from(
        (jsonDecode(File(AssetPaths.promptAudioManifest).readAsStringSync()) as Map<String, dynamic>)['clips'] as Map);
    for (final e in prompts.entries) {
      expect(clips[e.key], e.value,
          reason: 'No clip, or an old one, for "${e.key}". Run uv run tool/make_prompt_audio.py');
      expect(File(AssetPaths.promptAudio(e.key)).existsSync(), isTrue);
    }
  });

  test('every sentence has a story scene', () {
    final c = jsonDecode(File(AssetPaths.curriculum).readAsStringSync()) as Map<String, dynamic>;
    for (final s in c['sentences'] as List) {
      expect((s['scene'] as String? ?? '').isNotEmpty, isTrue, reason: 'Sentence ${s['id']} has no scene');
    }
  });
}
