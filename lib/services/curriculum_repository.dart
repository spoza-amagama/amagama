import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/asset_paths.dart';
import '../models/curriculum.dart';
import '../models/messages.dart';

class CurriculumRepository {
  Future<Curriculum> load() async {
    final raw = await rootBundle.loadString(AssetPaths.curriculum);
    return Curriculum.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  /// Message text -> clip file. Empty if the audio hasn't been generated.
  Future<Map<String, String>> loadMessageAudio() async {
    try {
      final raw = await rootBundle.loadString(AssetPaths.messageAudioManifest);
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return Map<String, String>.from(j['clips'] as Map);
    } catch (_) {
      return const {};
    }
  }

  /// Prompt id -> wording, from assets/data/prompts.json.
  Future<Map<String, String>> loadPrompts() async {
    try {
      final raw = await rootBundle.loadString(AssetPaths.prompts);
      return Map<String, String>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return const {};
    }
  }

  /// Prompt ids that have a clip made from their current wording.
  /// Empty if the audio hasn't been generated yet (the app stays silent).
  Future<Set<String>> loadPromptAudio(Map<String, String> prompts) async {
    try {
      final raw = await rootBundle.loadString(AssetPaths.promptAudioManifest);
      final clips = Map<String, String>.from((jsonDecode(raw) as Map<String, dynamic>)['clips'] as Map);
      return {
        for (final e in clips.entries)
          if (prompts[e.key] == e.value) e.key,
      };
    } catch (_) {
      return const {};
    }
  }

  Future<MessageLibrary> loadMessages() async {
    final raw = await rootBundle.loadString(AssetPaths.messages);
    return MessageLibrary.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
