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

  /// Phrase text -> clip file. Empty if the audio hasn't been generated.
  Future<Map<String, String>> loadMessageAudio() async {
    try {
      final raw = await rootBundle.loadString(AssetPaths.messageAudioManifest);
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return Map<String, String>.from(j['phrases'] as Map);
    } catch (_) {
      return const {};
    }
  }

  Future<MessageLibrary> loadMessages() async {
    final raw = await rootBundle.loadString(AssetPaths.messages);
    return MessageLibrary.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
