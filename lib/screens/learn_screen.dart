import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/curriculum.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';
import 'quiz_screen.dart';

/// Learn mode: hear the whole sentence, then tap each word to hear it alone.
/// The quiz button appears once every word has been tapped at least once.
class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key, required this.sentence});
  final Sentence sentence;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final Set<int> _heard = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<AppState>().saySentence(widget.sentence.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final words = app.curriculum.wordsOf(widget.sentence);
    final ready = _heard.length == words.length;

    return Scaffold(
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
                        WordTile(
                          width: size.width,
                          height: size.height,
                          // Show the sentence's own capitalisation for the first word.
                          text: i == 0 ? _capitalise(words[i].text) : words[i].text,
                          color: _heard.contains(i) ? const Color(0xFFFFF3C4) : Colors.white,
                          onTap: () {
                            setState(() => _heard.add(i));
                            app.sayWord(words[i].id);
                          },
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
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded, size: 32),
                  label: const Text('Play'),
                  onPressed: ready
                      ? () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => QuizScreen(sentence: widget.sentence)),
                          )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _capitalise(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
