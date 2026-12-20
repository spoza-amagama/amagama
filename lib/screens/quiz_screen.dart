import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/curriculum.dart';
import '../models/prompts.dart';
import '../state/app_state.dart';
import '../state/quiz_session.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/idle_nudge.dart';
import '../widgets/motion.dart';
import '../widgets/rockets.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';
import 'learn_screen.dart';
import 'story_screen.dart';

/// Quiz mode: hear a word, tap it from the sentence's 5 cards.
///
/// No-fail: a wrong card wobbles and fades, and the word is said again.
/// After two wrong taps the right card glows and pulses ("Look, here it is!"),
/// so every question ends with the child finding the word.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.sentence});
  final Sentence sentence;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late QuizSession _quiz;
  final Set<String> _triedIds = {}; // wrong cards on this question (faded)
  final Map<String, int> _shakes = {}; // card id -> wobble count
  String? _rightId;
  bool _locked = false;
  String _message = '';
  bool _newStory = false;

  AppState get _app => context.read<AppState>();

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final app = context.read<AppState>();
    _quiz = QuizSession.build(
      sentenceWords: app.curriculum.wordsOf(widget.sentence),
      pool: app.curriculum.wordsUpTo(widget.sentence.id),
      strength: app.wordStrengths,
    );
    _triedIds.clear();
    _shakes.clear();
    _rightId = null;
    _locked = false;
    _message = '';
    _newStory = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _quiz.finished) return;
      _app.sayAll([_app.promptClip(Prompt.quiz), _app.wordClip(_quiz.current.target.id)]);
    });
  }

  void _askCurrent() {
    if (!_quiz.finished) _app.sayWord(_quiz.current.target.id);
  }

  Future<void> _onTap(Word w) async {
    if (_locked) return;
    if (_quiz.answer(w)) {
      setState(() {
        _rightId = w.id;
        _locked = true;
      });
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() {
        _rightId = null;
        _triedIds.clear();
        _shakes.clear();
        _locked = false;
      });
      if (_quiz.finished) {
        await _finish();
      } else {
        _askCurrent();
      }
    } else {
      setState(() {
        _triedIds.add(w.id);
        _shakes[w.id] = (_shakes[w.id] ?? 0) + 1;
      });
      final target = _app.wordClip(_quiz.current.target.id);
      _app.sayAll([
        _app.promptClip(_quiz.showHint ? Prompt.hint : Prompt.tryAgain),
        target,
      ]);
    }
  }

  Future<void> _finish() async {
    final stars = _quiz.stars;
    final newStory = await _app.recordQuiz(widget.sentence.id, stars, outcomes: _quiz.outcomes);
    if (!mounted) return;
    // Show the message; read the whole sentence, then say the message.
    final message = _app.congratulate(stars);
    setState(() {
      _message = message;
      _newStory = newStory;
    });
    _app.sayAll([
      _app.sentenceClip(widget.sentence.id),
      _app.messageClip(message),
      if (newStory) _app.promptClip(Prompt.storyNew),
    ]);
  }

  void _openStory() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => StoryScreen(sentence: widget.sentence)),
      );

  @override
  Widget build(BuildContext context) {
    return IdleNudge(
      onIdle: () {
        if (!_quiz.finished) {
          _askCurrent();
        } else if (_newStory) {
          _app.say(Prompt.storyNew);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Sentence ${widget.sentence.id}'), actions: const [HomeButton(), HelpButton()]),
        body: SafeArea(child: _quiz.finished ? _results() : _question()),
      ),
    );
  }

  Widget _question() {
    final q = _quiz.current;
    final hint = _quiz.showHint;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          LinearProgressIndicator(
            value: _quiz.index / _quiz.total,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
          const Spacer(),
          IconButton.filled(
            iconSize: 64,
            tooltip: 'Hear the word again',
            icon: const Icon(Icons.hearing_rounded),
            onPressed: _askCurrent,
          ),
          const Spacer(),
          // Same equal-size, centred layout as Learn (2 + 2 + 1 on a phone).
          LayoutBuilder(
            builder: (context, box) {
              final size = uniformTileSize(box.maxWidth, q.options.length);
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: tileGap,
                runSpacing: tileGap,
                children: [
                  for (final w in q.options)
                    Shake(
                      trigger: _shakes[w.id] ?? 0,
                      child: Pulse(
                        active: hint && w.id == q.target.id,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 250),
                          opacity: _triedIds.contains(w.id) ? 0.35 : 1,
                          child: WordTile(
                            width: size.width,
                            height: size.height,
                            text: w.text,
                            fontSize: 38,
                            color: w.id == _rightId
                                ? AppColors.correct
                                : hint && w.id == q.target.id
                                    ? AppColors.hint
                                    : Colors.white,
                            onTap: () => _onTap(w),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _results() {
    final stars = _quiz.stars;
    final next = widget.sentence.id + 1;
    final hasNext = _app.curriculum.sentences.any((s) => s.id == next);
    final words = _app.curriculum.wordsOf(widget.sentence);
    // Scrolls on small phones (e.g. iPhone SE with the Story button showing);
    // on bigger screens the Spacers centre everything as before.
    final content = LayoutBuilder(
      builder: (context, screen) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: screen.maxHeight),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Spacer(),
                  // The whole sentence, laid out like Learn but not tappable.
                  // (IntrinsicHeight can't measure a LayoutBuilder, so size from the screen.)
                  Builder(
                    builder: (context) {
                      final size = uniformTileSize(screen.maxWidth - 40, words.length);
                      return Wrap(
                        alignment: WrapAlignment.center,
                        spacing: tileGap,
                        runSpacing: tileGap,
                        children: [
                          for (var i = 0; i < words.length; i++)
                            WordTile(
                              width: size.width,
                              height: size.height,
                              text:
                                  i == 0 ? words[i].text[0].toUpperCase() + words[i].text.substring(1) : words[i].text,
                              color: const Color(0xFFFFF3C4),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  IconButton.filled(
                    iconSize: 48,
                    tooltip: 'Hear the sentence',
                    icon: const Icon(Icons.volume_up_rounded),
                    onPressed: () => _app.saySentence(widget.sentence.id),
                  ),
                  const Spacer(),
                  // Stars only: no "4 / 10" score for a 5-year-old to read as failing.
                  StarRow(stars: stars, size: 60),
                  if (_message.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        _message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_newStory) ...[
                    Pulse(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.correct,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                        ),
                        icon: const Icon(Icons.auto_stories_rounded, size: 44),
                        label: const Text('Story'),
                        onPressed: _openStory,
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Again'),
                        onPressed: () => setState(_start),
                      ),
                      if (stars > 0 && hasNext)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: const Text('Next'),
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LearnScreen(
                                sentence: _app.curriculum.sentences.firstWhere((s) => s.id == next),
                              ),
                            ),
                          ),
                        ),
                      if (stars == 0 || !hasNext)
                        ElevatedButton.icon(
                          icon: const Icon(Icons.home_rounded),
                          label: const Text('Home'),
                          onPressed: () => Navigator.pop(context),
                        ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        Positioned.fill(child: content),
        if (stars > 0) const Positioned.fill(child: Rockets()),
      ],
    );
  }
}
