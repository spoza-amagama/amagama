import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../models/curriculum.dart';
import '../state/app_state.dart';
import '../state/quiz_session.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/fireworks.dart';
import 'help_screen.dart';
import 'learn_screen.dart';

/// Quiz mode: hear a word, tap it from the sentence's 5 cards.
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.sentence});
  final Sentence sentence;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late QuizSession _quiz;
  String? _wrongId;
  String? _rightId;
  bool _locked = false;
  String _message = '';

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
    );
    _wrongId = _rightId = null;
    _locked = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _askCurrent());
  }

  void _askCurrent() {
    if (!_quiz.finished) _app.sayWord(_quiz.current.target.id);
  }

  Future<void> _onTap(Word w) async {
    if (_locked) return;
    if (_quiz.answer(w)) {
      setState(() {
        _rightId = w.id;
        _wrongId = null;
        _locked = true;
      });
      _app.audio.playTap();
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() {
        _rightId = null;
        _locked = false;
      });
      if (_quiz.finished) {
        await _finish();
      } else {
        _askCurrent();
      }
    } else {
      setState(() => _wrongId = w.id);
      _app.sayWord(_quiz.current.target.id); // repeat the word to help
    }
  }

  Future<void> _finish() async {
    final stars = _quiz.stars;
    await _app.recordQuiz(widget.sentence.id, stars);
    if (!mounted) return;
    // Show the finished screen with the whole sentence and a message.
    setState(() => _message = _app.congratulate(stars));
    // Read the whole sentence, then the reward voice.
    await _app.audio.playSentenceAndWait(widget.sentence.id, _app.voice);
    if (!mounted || !_quiz.finished) return;
    _app.audio.playReward(switch (stars) {
      3 => RewardTier.gold,
      2 => RewardTier.silver,
      1 => RewardTier.bronze,
      _ => RewardTier.regular,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Sentence ${widget.sentence.id}'), actions: const [HelpButton()]),
      body: SafeArea(child: _quiz.finished ? _results() : _question()),
    );
  }

  Widget _question() {
    final q = _quiz.current;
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
                    WordTile(
                      width: size.width,
                      height: size.height,
                      text: w.text,
                      fontSize: 38,
                      color: w.id == _rightId
                          ? AppColors.correct
                          : w.id == _wrongId
                              ? const Color(0xFFFFCDD2)
                              : Colors.white,
                      onTap: () => _onTap(w),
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
    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Spacer(),
          // The whole sentence, laid out like Learn but not tappable.
          LayoutBuilder(
            builder: (context, box) {
              final size = uniformTileSize(box.maxWidth, words.length);
              return Wrap(
                alignment: WrapAlignment.center,
                spacing: tileGap,
                runSpacing: tileGap,
                children: [
                  for (var i = 0; i < words.length; i++)
                    WordTile(
                      width: size.width,
                      height: size.height,
                      text: i == 0
                          ? words[i].text[0].toUpperCase() + words[i].text.substring(1)
                          : words[i].text,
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
          StarRow(stars: stars, size: 60),
          const SizedBox(height: 12),
          Text('${_quiz.score} / ${_quiz.total}',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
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
    );
    return Stack(
      children: [
        Positioned.fill(child: content),
        if (stars > 0) const Positioned.fill(child: Fireworks()),
      ],
    );
  }
}
