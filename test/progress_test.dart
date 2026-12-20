import 'package:amagama/core/asset_paths.dart';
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
          for (var i = 1; i <= 3; i++)
            {
              'id': i,
              'text': 'A',
              'words': ['a']
            },
        ],
      });

  @override
  Future<MessageLibrary> loadMessages() async => MessageLibrary.fromJson({});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A fresh app with saved data [saved]. Adds a player called Sam unless
  /// the saved data already has players (or [addSam] is false).
  Future<AppState> freshApp([Map<String, Object> saved = const {}, bool addSam = true]) async {
    SharedPreferences.setMockInitialValues(saved);
    final app = AppState(repo: _FakeRepo());
    await app.init();
    if (addSam && app.players.isEmpty) await app.addPlayer('Sam', 0);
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

  test('progress from before players existed becomes "Player 1"', () async {
    final app = await freshApp({
      'amagama.v2.avatar': 5,
      'amagama.v2.voice': 'boy',
      'amagama.v2.stars.1': 2,
    });
    expect(app.players.map((p) => p.name), ['Player 1']);
    expect(app.player!.avatar, 5);
    expect(app.voice.name, 'boy');
    expect(app.isUnlocked(2), isTrue);
    expect(app.totalStars, 2);
  });

  test('each player has their own stars, voice and animal', () async {
    final app = await freshApp();
    final sam = app.player!.id;
    await app.recordQuiz(1, 3);
    await app.setVoice(Voice.boy);

    await app.addPlayer('Mia', 4); // becomes the current player
    expect(app.player!.name, 'Mia');
    expect(app.totalStars, 0);
    expect(app.isUnlocked(2), isFalse);
    expect(app.voice, Voice.girl);
    await app.recordQuiz(1, 1);

    await app.switchPlayer(sam);
    expect(app.totalStars, 3);
    expect(app.voice, Voice.boy);
    expect(app.avatar, 0);
  });

  test('names must be present, short and different', () async {
    final app = await freshApp();
    expect(app.nameProblem(''), isNotNull);
    expect(app.nameProblem('  '), isNotNull);
    expect(app.nameProblem('sam'), isNotNull); // Sam exists (any case)
    expect(app.nameProblem('Sam', exceptId: app.player!.id), isNull); // own name
    expect(app.nameProblem('A' * 21), isNotNull);
    expect(app.nameProblem('Mia'), isNull);
  });

  test('removing a player deletes their progress only', () async {
    final app = await freshApp();
    final sam = app.player!.id;
    await app.recordQuiz(1, 3);
    await app.addPlayer('Mia', 1);
    final mia = app.player!.id;
    await app.recordQuiz(1, 2);

    await app.deletePlayer(mia);
    expect(app.hasPlayer, isFalse); // asks "Who's playing?"
    expect(app.players.map((p) => p.name), ['Sam']);
    await app.switchPlayer(sam);
    expect(app.totalStars, 3);
  });

  test('a brand-new install has no players', () async {
    final app = await freshApp(const {}, false);
    expect(app.players, isEmpty);
    expect(app.hasPlayer, isFalse);
  });

  test('reset clears scores, unlocks, stories and word practice', () async {
    final app = await freshApp();
    await app.recordQuiz(1, 3, outcomes: {
      'a': [true]
    });
    await app.resetProgress();
    expect(app.totalStars, 0);
    expect(app.isUnlocked(2), isFalse);
    expect(app.stories, isEmpty);
    expect(app.wordStrengths, isEmpty);
  });

  test('a story opens at 2 stars, once, and stays open after a worse replay', () async {
    final app = await freshApp();
    expect(await app.recordQuiz(1, 1), isFalse);
    expect(app.hasStory(1), isFalse);
    expect(await app.recordQuiz(1, 2), isTrue); // newly opened
    expect(await app.recordQuiz(1, 3), isFalse); // already open
    await app.recordQuiz(1, 0);
    expect(app.hasStory(1), isTrue);
    expect(app.stories, [1]);
  });

  test('quiz results update each word\'s strength', () async {
    final app = await freshApp();
    await app.recordQuiz(1, 3, outcomes: {
      'a': [true, true]
    });
    expect(app.wordStrengths['a'], 2);
    await app.recordQuiz(1, 1, outcomes: {
      'a': [false, true]
    });
    expect(app.wordStrengths['a'], 1); // 2 → 0 → 1
  });

  test('spoken help is on by default and per player', () async {
    final app = await freshApp();
    expect(app.spokenHelp, isTrue);
    await app.setSpokenHelp(false);
    expect(app.spokenHelp, isFalse);
    await app.addPlayer('Mia', 1);
    expect(app.spokenHelp, isTrue);
  });
}
