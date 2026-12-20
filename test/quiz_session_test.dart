import 'dart:math';

import 'package:amagama/models/curriculum.dart';
import 'package:amagama/state/quiz_session.dart';
import 'package:flutter_test/flutter_test.dart';

Word w(String id) => Word(id: id, text: id, firstSentence: 1);

void main() {
  final sentence = ['cats', 'sit', 'on', 'the', 'mat'].map(w).toList();

  QuizSession build([int seed = 1]) => QuizSession.build(sentenceWords: sentence, pool: sentence, random: Random(seed));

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

  test('after two wrong taps the hint shows; it clears on the next question', () {
    final q = build();
    final wrong = q.current.options.where((o) => o.id != q.current.target.id).toList();
    q.answer(wrong[0]);
    expect(q.showHint, isFalse);
    q.answer(wrong[1]);
    expect(q.showHint, isTrue);
    q.answer(q.current.target);
    expect(q.showHint, isFalse);
  });

  test('a missed word comes back once at the end, unscored', () {
    final q = build();
    final missed = q.current.target;
    q.answer(q.current.options.firstWhere((o) => o.id != missed.id));
    q.answer(missed);
    expect(q.total, 11);
    expect(q.scoredTotal, 10);
    expect(q.questions.last.target.id, missed.id);
    expect(q.questions.last.scored, isFalse);
    while (!q.finished) {
      q.answer(q.current.target);
    }
    expect(q.score, 9); // the retry adds practice, not points
    expect(q.outcomes[missed.id], [false, true, true]); // miss, its 2nd ask, the retry
  });

  test('known words are asked once, the rest twice', () {
    final strong = {'cats': 3, 'sit': 5};
    final q = QuizSession.build(sentenceWords: sentence, pool: sentence, strength: strong, random: Random(2));
    final ids = q.questions.map((x) => x.target.id).toList();
    expect(ids.where((id) => id == 'cats').length, 1);
    expect(ids.where((id) => id == 'sit').length, 1);
    expect(ids.where((id) => id == 'mat').length, 2);
    expect(q.total, 8);
  });

  test('up to 3 weak earlier words are mixed in, weakest first; unseen ones are not', () {
    final earlier = ['i', 'see', 'you', 'and', 'him', 'she'].map(w).toList();
    final strength = {'i': 0, 'see': 1, 'you': 2, 'and': 4, 'him': 1}; // "she" never quizzed
    for (var seed = 0; seed < 20; seed++) {
      final q = QuizSession.build(
        sentenceWords: sentence,
        pool: [...earlier, ...sentence],
        strength: strength,
        random: Random(seed),
      );
      final review = q.questions.where((x) => !sentence.any((s) => s.id == x.target.id)).toList();
      expect(review.map((x) => x.target.id).toSet(), {'i', 'see', 'him'});
      for (final r in review) {
        expect(r.scored, isTrue);
        expect(r.options.length, 5);
        expect(r.options.where((o) => o.id == r.target.id).length, 1);
      }
      expect(q.total, 13);
      expect(q.questions.first.target.id, isNot(anyOf('i', 'see', 'him'))); // starts on the sentence
    }
  });

  test('strength: up one for a first-try, down two after a miss, within 0–5', () {
    expect(QuizSession.nextStrength(0, true), 1);
    expect(QuizSession.nextStrength(5, true), 5);
    expect(QuizSession.nextStrength(3, false), 1);
    expect(QuizSession.nextStrength(1, false), 0);
  });
}
