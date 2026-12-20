import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:amagama/core/asset_paths.dart';
import 'package:amagama/models/messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = jsonDecode(File(AssetPaths.messages).readAsStringSync()) as Map<String, dynamic>;
  final lib = MessageLibrary.fromJson(json);

  test('every tier has at least one message', () {
    for (var stars = 0; stars <= 3; stars++) {
      expect(lib.messagesFor(stars), isNotEmpty, reason: 'No messages for $stars stars');
    }
  });

  test('messages only use known placeholders', () {
    for (var stars = 0; stars <= 3; stars++) {
      for (final m in lib.messagesFor(stars)) {
        final unknown = RegExp(r'\{[^}]*\}')
            .allMatches(m)
            .map((x) => x.group(0)!)
            .where((p) => !MessageLibrary.placeholders.contains(p));
        expect(unknown, isEmpty, reason: 'Unknown placeholder in: $m');
      }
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
}
