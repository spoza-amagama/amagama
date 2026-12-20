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
    final c = lib.pick(stars: 3, total: 3, max: 60, random: Random(1))!;
    expect(c.text.contains('{'), isFalse);
  });

  test('splits a message into spoken pieces', () {
    final parts = MessageLibrary.split('Well done! You have earned {stars}. You have {total} in total.');
    expect(parts.map((p) => '${p.isNumber ? '#' : ''}${p.value}').toList(),
        ['Well done! You have earned', '#stars', 'You have', '#total', 'in total.']);
  });

  test('spoken audio exists for every message (run tool/make_message_audio.py)', () {
    final manifestFile = File(AssetPaths.messageAudioManifest);
    expect(manifestFile.existsSync(), isTrue,
        reason: 'No message audio yet: run  python3 tool/make_message_audio.py');
    final manifest = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    final phrases = Map<String, String>.from(manifest['phrases'] as Map);
    final max = manifest['max'] as int;

    for (final m in allMessages) {
      for (final p in MessageLibrary.split(m).where((p) => !p.isNumber)) {
        expect(phrases.containsKey(p.value), isTrue,
            reason: 'No audio for "${p.value}". Re-run python3 tool/make_message_audio.py');
        expect(File(AssetPaths.messagePhrase(phrases[p.value]!)).existsSync(), isTrue);
      }
    }
    for (var n = 0; n <= max; n++) {
      expect(File(AssetPaths.messageStars(n)).existsSync(), isTrue, reason: 'Missing stars_$n');
    }
    expect(File(AssetPaths.messageNumber(max)).existsSync(), isTrue);
  });
}
