import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:amagama/core/asset_paths.dart';
import 'package:amagama/models/messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = jsonDecode(File(AssetPaths.messages).readAsStringSync()) as Map<String, dynamic>;
  final lib = MessageLibrary.fromJson(json);
  final allMessages = [for (var s = 0; s <= 3; s++) ...lib.messagesFor(s)];

  test('every tier has at least one message', () {
    for (var stars = 0; stars <= 3; stars++) {
      expect(lib.messagesFor(stars), isNotEmpty, reason: 'No messages for $stars stars');
    }
  });

  test('messages only use known placeholders', () {
    for (final m in allMessages) {
      final unknown = RegExp(r'\{[^}]*\}')
          .allMatches(m)
          .map((x) => x.group(0)!)
          .where((p) => !MessageLibrary.placeholders.contains(p));
      expect(unknown, isEmpty, reason: 'Unknown placeholder in: $m');
    }
  });

  test('fills numbers with the right plural', () {
    expect(
      MessageLibrary.fill('You have earned {stars}. You have {total} of {max}.', stars: 1, total: 12, max: 60),
      'You have earned 1 star. You have 12 stars of 60.',
    );
    final m = lib.pick(stars: 3, total: 3, max: 60, random: Random(1));
    expect(m.contains('{'), isFalse);
  });

  test('every message has a spoken clip (run python3 tool/make_message_audio.py)', () {
    final f = File(AssetPaths.messageAudioManifest);
    expect(f.existsSync(), isTrue, reason: 'No message audio yet: run python3 tool/make_message_audio.py');
    final clips = Map<String, String>.from(
        (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['clips'] as Map);
    for (final m in allMessages.where((m) => !m.contains('{'))) {
      expect(clips.containsKey(m), isTrue,
          reason: 'No audio for "$m". Re-run python3 tool/make_message_audio.py');
      expect(File(AssetPaths.messageAudio(clips[m]!)).existsSync(), isTrue);
    }
  });
}
