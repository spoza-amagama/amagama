import 'dart:math';

import '../models/curriculum.dart';

class QuizQuestion {
  final Word target;
  final List<Word> options; // includes target, shuffled

  /// False for a missed word coming back at the end: it gives practice
  /// but never counts towards (or against) the stars.
  final bool scored;

  QuizQuestion(this.target, this.options, {this.scored = true});
}

/// Pure quiz logic (no Flutter), so it is easy to unit-test.
///
/// Mechanic: the child hears a word and taps it from the sentence's 5 words
/// (reshuffled every question).
///
/// No-fail: a wrong tap never ends a question. After [hintAfter] wrong taps
/// the screen shows the right card, so every question ends in success.
/// Only a correct first tap scores.
///
/// Adaptive: every word has a strength, 0–[maxStrength], kept per player.
/// - A sentence word the child already knows ([strongAt] or more) is asked
///   once; the others twice.
/// - Up to [maxReview] weak words from earlier sentences are mixed in.
/// - A word missed in this game comes back once at the end (unscored).
class QuizSession {
  static const repeatsPerWord = 2;
  static const optionCount = 5;
  static const maxStrength = 5;
  static const strongAt = 3;
  static const maxReview = 3;
  static const maxRetries = 3;
  static const hintAfter = 2;

  /// A word's new strength after one question: up one for a correct first
  /// tap, down two after a miss.
  static int nextStrength(int current, bool firstTry) => firstTry ? min(current + 1, maxStrength) : max(current - 2, 0);

  final List<QuizQuestion> questions; // growable: retries are added
  final List<Word> _sentenceWords;
  final List<Word> _base; // options for a sentence word
  final Random _rand;

  int index = 0;
  int score = 0;

  /// Wrong taps on the current question.
  int misses = 0;
  int _retries = 0;

  /// First-try result of every question answered, by word id, in order.
  final Map<String, List<bool>> outcomes = {};

  QuizSession._(this.questions, this._sentenceWords, this._base, this._rand);

  factory QuizSession.build({
    required List<Word> sentenceWords,
    required List<Word> pool, // all words learned so far
    Map<String, int> strength = const {}, // word id -> strength; absent = never quizzed
    Random? random,
  }) {
    final rand = random ?? Random();
    final unique = {for (final w in sentenceWords) w.id: w}.values.toList();
    bool strong(Word w) => (strength[w.id] ?? 0) >= strongAt;

    // Every word once, then the ones not yet known a second time,
    // avoiding the same word back-to-back.
    final order = <Word>[];
    for (var r = 0; r < repeatsPerWord; r++) {
      final round = (r == 0 ? List<Word>.of(unique) : unique.where((w) => !strong(w)).toList())..shuffle(rand);
      if (order.isNotEmpty && round.length > 1 && round.first.id == order.last.id) {
        round.add(round.removeAt(0));
      }
      order.addAll(round);
    }

    // Always offer every word of the sentence. Only if a sentence ever has
    // fewer than 5 different words, top up with earlier words.
    final extras = pool.where((w) => !unique.any((u) => u.id == w.id)).toList()..shuffle(rand);
    final base = [...unique, ...extras.take((optionCount - unique.length).clamp(0, optionCount))];

    final questions = [
      for (final target in order) QuizQuestion(target, List<Word>.of(base)..shuffle(rand)),
    ];

    // Weak words from earlier sentences, weakest first, spread through the game.
    final review = pool
        .where((w) => !unique.any((u) => u.id == w.id))
        .where((w) => strength.containsKey(w.id) && !strong(w))
        .toList()
      ..shuffle(rand)
      ..sort((a, b) => strength[a.id]!.compareTo(strength[b.id]!));
    final picked = review.take(maxReview).toList();
    for (var i = 0; i < picked.length; i++) {
      final at = ((i + 1) * (questions.length + i) / (picked.length + 1)).round();
      questions.insert(at, QuizQuestion(picked[i], _reviewOptions(picked[i], unique, rand)));
    }

    return QuizSession._(questions, unique, base, rand);
  }

  /// A review word among (up to) 4 of this sentence's words.
  static List<Word> _reviewOptions(Word target, List<Word> sentence, Random rand) =>
      [target, ...(List<Word>.of(sentence)..shuffle(rand)).take(optionCount - 1)]..shuffle(rand);

  List<Word> _optionsFor(Word target) => _sentenceWords.any((w) => w.id == target.id)
      ? (List<Word>.of(_base)..shuffle(_rand))
      : _reviewOptions(target, _sentenceWords, _rand);

  bool get finished => index >= questions.length;
  QuizQuestion get current => questions[index];

  /// All questions, including missed words that came back.
  int get total => questions.length;

  /// Questions that count towards the stars.
  int get scoredTotal => questions.where((q) => q.scored).length;

  /// After enough wrong taps, show the child the right card.
  bool get showHint => misses >= hintAfter;

  /// Returns true if [w] is correct. Advances only on a correct answer.
  bool answer(Word w) {
    final q = current;
    if (w.id != q.target.id) {
      misses++;
      return false;
    }
    final firstTry = misses == 0;
    if (firstTry && q.scored) score++;
    (outcomes[q.target.id] ??= []).add(firstTry);
    if (!firstTry && q.scored && _retries < maxRetries) {
      _retries++;
      questions.add(QuizQuestion(q.target, _optionsFor(q.target), scored: false));
    }
    misses = 0;
    index++;
    return true;
  }

  /// 0–3 stars from first-try accuracy on the scored questions.
  int get stars {
    final pct = scoredTotal == 0 ? 0 : score / scoredTotal;
    if (pct >= 0.9) return 3;
    if (pct >= 0.7) return 2;
    if (pct >= 0.5) return 1;
    return 0;
  }
}
