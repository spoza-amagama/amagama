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

  Future<MessageLibrary> loadMessages() async {
    final raw = await rootBundle.loadString(AssetPaths.messages);
    return MessageLibrary.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }
}
