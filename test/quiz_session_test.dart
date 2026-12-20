import 'dart:math';

import 'package:amagama/models/curriculum.dart';
import 'package:amagama/state/quiz_session.dart';
import 'package:flutter_test/flutter_test.dart';

Word w(String id) => Word(id: id, text: id, firstSentence: 1);

void main() {
  final sentence = ['cats', 'sit', 'on', 'the', 'mat'].map(w).toList();

  QuizSession build([int seed = 1]) =>
      QuizSession.build(sentenceWords: sentence, pool: sentence, random: Random(seed));

  test('asks each word twice, never the same word back-to-back', () {
    for (var seed = 0; seed < 50; seed++) {
      final q = build(seed);
      expect(q.total, 10);
      final ids = q.questions.map((x) => x.target.id).toList();
      for (final s in sentence) {
        expect(ids.where((id) => id == s.id).length, 2);
      }
      for (var i = 1; i < ids.length; i++) {
        expect(ids[i], isNot(ids[i - 1]));
      }
    }
  });

  test('options are all 5 sentence words', () {
    final ids = sentence.map((w) => w.id).toSet();
    for (final q in build().questions) {
      expect(q.options.length, 5);
      expect(q.options.map((o) => o.id).toSet(), ids);
    }
  });

  test('perfect run = 3 stars; a miss still advances only on the right answer', () {
    final q = build();
    while (!q.finished) {
      expect(q.answer(q.current.target), isTrue);
    }
    expect(q.score, 10);
    expect(q.stars, 3);

    final q2 = build();
    final wrong = q2.current.options.firstWhere((o) => o.id != q2.current.target.id);
    expect(q2.answer(wrong), isFalse);
    expect(q2.index, 0);
    q2.answer(q2.current.target); // correct after a miss: no point
    while (!q2.finished) {
      q2.answer(q2.current.target);
    }
    expect(q2.score, 9);
    expect(q2.stars, 3);
  });
}
