import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/curriculum.dart';
import '../models/prompts.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/idle_nudge.dart';
import '../widgets/motion.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';
import 'quiz_screen.dart';

/// Learn mode: hear the whole sentence, then tap each word to hear it alone.
/// The quiz button appears once every word has been tapped at least once.
///
/// Spoken: the sentence, then "Now tap each word to hear it". When every word
/// has been heard: "Now tap the big play button", and the button pulses.
/// If the child waits, the next word to try pulses and the instruction repeats.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key, required this.sentence});
  final Sentence sentence;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final Set<int> _heard = {};
  bool _nudged = false; // show the next word to tap

  AppState get _app => context.read<AppState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _app.sayAll([_app.sentenceClip(widget.sentence.id), _app.promptClip(Prompt.learn)]);
    });
  }

  void _onWordTap(int i, Word w) {
    final wasReady = _heard.length == _app.curriculum.wordsOf(widget.sentence).length;
    setState(() {
      _heard.add(i);
      _nudged = false;
    });
    final nowReady = _heard.length == _app.curriculum.wordsOf(widget.sentence).length;
    _app.sayAll([
      _app.wordClip(w.id),
      if (nowReady && !wasReady) _app.promptClip(Prompt.learnReady),
    ]);
  }

  void _onIdle(bool ready) {
    if (ready) {
      _app.say(Prompt.learnReady);
    } else {
      setState(() => _nudged = true);
      _app.say(Prompt.learnNudge);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final words = app.curriculum.wordsOf(widget.sentence);
    final ready = _heard.length == words.length;
    final nextToTry = List.generate(words.length, (i) => i).where((i) => !_heard.contains(i)).firstOrNull;

    return IdleNudge(
      onIdle: () => _onIdle(ready),
      child: Scaffold(
        appBar: AppBar(title: Text('Sentence ${widget.sentence.id}'), actions: const [HomeButton(), HelpButton()]),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Spacer(),
                LayoutBuilder(
                  builder: (context, box) {
                    final size = uniformTileSize(box.maxWidth, words.length);
                    return Wrap(
                      alignment: WrapAlignment.center,
                      spacing: tileGap,
                      runSpacing: tileGap,
                      children: [
                        for (var i = 0; i < words.length; i++)
                          Pulse(
                            active: _nudged && i == nextToTry,
                            child: WordTile(
                              width: size.width,
                              height: size.height,
                              // Show the sentence's own capitalisation for the first word.
                              text: i == 0 ? _capitalise(words[i].text) : words[i].text,
                              color: _heard.contains(i) ? const Color(0xFFFFF3C4) : Colors.white,
                              onTap: () => _onWordTap(i, words[i]),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 28),
                IconButton.filled(
                  iconSize: 56,
                  tooltip: 'Hear the sentence',
                  icon: const Icon(Icons.volume_up_rounded),
                  onPressed: () => app.saySentence(widget.sentence.id),
                ),
                const Spacer(),
                AnimatedOpacity(
                  opacity: ready ? 1 : 0.3,
                  duration: const Duration(milliseconds: 300),
                  child: Pulse(
                    active: ready,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 48),
                      label: const Text('Play'),
                      onPressed: ready
                          ? () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => QuizScreen(sentence: widget.sentence)),
                              )
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
