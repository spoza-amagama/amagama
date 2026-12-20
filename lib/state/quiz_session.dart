import 'dart:math';

import '../models/curriculum.dart';

class QuizQuestion {
  final Word target;
  final List<Word> options; // includes target, shuffled
  QuizQuestion(this.target, this.options);
}

/// Pure quiz logic (no Flutter), so it is easy to unit-test.
///
/// Mechanic: the child hears a word and taps it from the sentence's 5 words
/// (reshuffled every question).
/// Each of the sentence's 5 words is asked twice (10 questions).
/// Only a correct first tap scores; a wrong tap lets them try again.
class QuizSession {
  static const repeatsPerWord = 2;
  static const optionCount = 5;

  final List<QuizQuestion> questions;
  int index = 0;
  int score = 0;
  bool _missedCurrent = false;

  QuizSession._(this.questions);

  factory QuizSession.build({
    required List<Word> sentenceWords,
    required List<Word> pool, // all words learned so far
    Random? random,
  }) {
    final rand = random ?? Random();
    final unique = {for (final w in sentenceWords) w.id: w}.values.toList();

    // Ask each word twice, shuffled, avoiding the same word back-to-back.
    final order = <Word>[];
    for (var r = 0; r < repeatsPerWord; r++) {
      final round = List<Word>.of(unique)..shuffle(rand);
      if (order.isNotEmpty && round.length > 1 && round.first.id == order.last.id) {
        round.add(round.removeAt(0));
      }
      order.addAll(round);
    }

    // Always offer every word of the sentence. Only if a sentence ever has
    // fewer than 5 different words, top up with earlier words.
    final extras = pool.where((w) => !unique.any((u) => u.id == w.id)).toList()..shuffle(rand);
    final base = [...unique, ...extras.take((optionCount - unique.length).clamp(0, optionCount))];
    final questions = order.map((target) {
      final options = List<Word>.of(base)..shuffle(rand);
      return QuizQuestion(target, options);
    }).toList();

    return QuizSession._(questions);
  }

  bool get finished => index >= questions.length;
  QuizQuestion get current => questions[index];
  int get total => questions.length;

  /// Returns true if [w] is correct. Advances only on a correct answer.
  bool answer(Word w) {
    if (w.id != current.target.id) {
      _missedCurrent = true;
      return false;
    }
    if (!_missedCurrent) score++;
    _missedCurrent = false;
    index++;
    return true;
  }

  /// 0–3 stars from first-try accuracy.
  int get stars {
    final pct = score / total;
    if (pct >= 0.9) return 3;
    if (pct >= 0.7) return 2;
    if (pct >= 0.5) return 1;
    return 0;
  }
}
