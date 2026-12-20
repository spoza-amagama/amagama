class Word {
  final String id; // file-safe slug, e.g. "its"
  final String text; // what the child sees, e.g. "it's"
  final int firstSentence;

  const Word({required this.id, required this.text, required this.firstSentence});

  factory Word.fromJson(Map<String, dynamic> j) => Word(
        id: j['id'] as String,
        text: j['text'] as String,
        firstSentence: j['firstSentence'] as int,
      );
}

class Sentence {
  final int id; // 1..20
  final String text;
  final List<String> wordIds;

  /// A few emoji that set the scene for the sentence's story.
  final String scene;

  const Sentence({required this.id, required this.text, required this.wordIds, this.scene = ''});

  factory Sentence.fromJson(Map<String, dynamic> j) => Sentence(
        id: j['id'] as int,
        text: j['text'] as String,
        wordIds: List<String>.from(j['words'] as List),
        scene: j['scene'] as String? ?? '',
      );
}

class Curriculum {
  final List<Sentence> sentences;
  final Map<String, Word> words;

  Curriculum({required this.sentences, required this.words});

  factory Curriculum.fromJson(Map<String, dynamic> j) {
    final words = {
      for (final w in (j['words'] as List)) (w['id'] as String): Word.fromJson(w as Map<String, dynamic>),
    };
    final sentences = (j['sentences'] as List).map((s) => Sentence.fromJson(s as Map<String, dynamic>)).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return Curriculum(sentences: sentences, words: words);
  }

  List<Word> wordsOf(Sentence s) => s.wordIds.map((id) => words[id]!).toList();

  /// Words introduced up to and including [sentenceId] (used for quiz distractors).
  List<Word> wordsUpTo(int sentenceId) => words.values.where((w) => w.firstSentence <= sentenceId).toList();
}
