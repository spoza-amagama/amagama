import 'package:amagama/models/curriculum.dart';
import 'package:amagama/models/messages.dart';
import 'package:amagama/services/curriculum_repository.dart';
import 'package:amagama/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Three tiny sentences, no assets needed.
class _FakeRepo extends CurriculumRepository {
  @override
  Future<Curriculum> load() async => Curriculum.fromJson({
        'words': [
          {'id': 'a', 'text': 'a', 'firstSentence': 1},
        ],
        'sentences': [
          for (var i = 1; i <= 3; i++) {'id': i, 'text': 'A', 'words': ['a']},
        ],
      });

  @override
  Future<MessageLibrary> loadMessages() async => MessageLibrary.fromJson({});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> freshApp([Map<String, Object> saved = const {}]) async {
    SharedPreferences.setMockInitialValues(saved);
    final app = AppState(repo: _FakeRepo());
    await app.init();
    return app;
  }

  test('a replay replaces the earlier score (2+2+1=5, then 2+2+3=7)', () async {
    final app = await freshApp();
    expect(app.totalStars, 0);
    expect(app.possibleStars, 0);

    await app.recordQuiz(1, 2);
    await app.recordQuiz(2, 2);
    await app.recordQuiz(3, 1);
    expect(app.totalStars, 5);
    expect(app.possibleStars, 9);

    await app.recordQuiz(3, 3); // replay sentence 3
    expect(app.totalStars, 7);
    expect(app.possibleStars, 9); // still 3 sentences played
    expect(app.starsFor(3), 3);
  });

  test('a worse replay lowers the score but never relocks the next sentence', () async {
    final app = await freshApp();
    await app.recordQuiz(1, 2);
    expect(app.isUnlocked(2), isTrue);

    await app.recordQuiz(1, 0);
    expect(app.starsFor(1), 0);
    expect(app.totalStars, 0);
    expect(app.isUnlocked(2), isTrue);
  });

  test('progress saved by an earlier build keeps its unlocks', () async {
    final app = await freshApp({'amagama.v2.stars.1': 2});
    expect(app.isUnlocked(2), isTrue);
    expect(app.totalStars, 2);
  });

  test('reset clears scores and unlocks', () async {
    final app = await freshApp();
    await app.recordQuiz(1, 3);
    await app.resetProgress();
    expect(app.totalStars, 0);
    expect(app.isUnlocked(2), isFalse);
  });
}
