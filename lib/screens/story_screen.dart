import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../models/curriculum.dart';
import '../models/prompts.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/idle_nudge.dart';
import '../widgets/motion.dart';
import '../widgets/nav_buttons.dart';
import '../widgets/rockets.dart';
import 'help_screen.dart';

enum _Phase { watch, yourTurn, done }

/// A sentence's story: the reward for winning it with 2 or more stars.
///
/// 1. Watch: the child's animal stars in a little scene. The narrator reads
///    the sentence, then each word lights up as it is said, and the animal hops.
/// 2. Your turn: "Now you read it!" The child taps the words in order;
///    the next one pulses. Each tap says the word.
/// 3. Done: the animal spins, rockets fly, and the sentence is read once more.
class StoryScreen extends StatefulWidget {
  const StoryScreen({super.key, required this.sentence});
  final Sentence sentence;

  @override
  State<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> with TickerProviderStateMixin {
  late final AppState _app;
  _Phase _phase = _Phase.watch;
  int? _lit; // word being read now (watch)
  bool _allLit = false; // whole sentence being read (watch)
  int _next = 0; // next word to tap (your turn)

  late final AnimationController _hop = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final AnimationController _bob = AnimationController(vsync: this, duration: const Duration(seconds: 2))
    ..repeat(reverse: true);

  List<Word> get _words => _app.curriculum.wordsOf(widget.sentence);

  @override
  void initState() {
    super.initState();
    _app = context.read<AppState>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _watch();
    });
  }

  @override
  void dispose() {
    _app.audio.stopSpeech();
    _hop.dispose();
    _spin.dispose();
    _bob.dispose();
    super.dispose();
  }

  Future<void> _watch() async {
    setState(() {
      _phase = _Phase.watch;
      _next = 0;
      _lit = null;
      _allLit = false;
    });
    final ok = await _app.sayAll(
      [_app.sentenceClip(widget.sentence.id), for (final w in _words) _app.wordClip(w.id)],
      onClip: (i) {
        if (!mounted) return;
        setState(() {
          _allLit = i == 0;
          _lit = i == 0 ? null : i - 1;
        });
        _hop.forward(from: 0);
      },
    );
    if (!mounted || !ok || _phase != _Phase.watch) return;
    setState(() {
      _phase = _Phase.yourTurn;
      _lit = null;
      _allLit = false;
    });
    _app.say(Prompt.storyYourTurn);
  }

  void _tapWord(int i) {
    if (_phase == _Phase.watch) return; // let the narrator finish
    final w = _words[i];
    if (_phase == _Phase.yourTurn && i == _next) {
      setState(() => _next++);
      _hop.forward(from: 0);
      if (_next == _words.length) {
        setState(() => _phase = _Phase.done);
        _spin.forward(from: 0);
        _app.sayAll([
          _app.wordClip(w.id),
          _app.sentenceClip(widget.sentence.id),
          _app.promptClip(Prompt.storyDone),
        ]);
        return;
      }
    }
    _app.sayWord(w.id); // any other tap just says the word
  }

  static const _skies = [
    [Color(0xFF81D4FA), Color(0xFFE1F5FE)],
    [Color(0xFFA5D6A7), Color(0xFFF1F8E9)],
    [Color(0xFFFFCC80), Color(0xFFFFF3E0)],
    [Color(0xFFCE93D8), Color(0xFFF3E5F5)],
    [Color(0xFF80CBC4), Color(0xFFE0F2F1)],
  ];

  @override
  Widget build(BuildContext context) {
    final words = _words;
    final sky = _skies[(widget.sentence.id - 1) % _skies.length];

    final content = Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: sky,
                ),
              ),
              child: AnimatedBuilder(
                animation: Listenable.merge([_hop, _spin, _bob]),
                // Scales down to fit small phones (iPhone SE, compact Pixels).
                builder: (context, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: FittedBox(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Transform.translate(
                          offset: Offset(0, -sin(pi * _hop.value) * 40),
                          child: Transform.rotate(
                            angle: _spin.value * 2 * pi,
                            child: CircleAvatar(
                              radius: 72,
                              backgroundColor: Colors.white,
                              backgroundImage: AssetImage(AssetPaths.avatar(_app.avatar)),
                            ),
                          ),
                        ),
                        if (widget.sentence.scene.isNotEmpty) ...[
                          const SizedBox(width: 32),
                          Transform.translate(
                            offset: Offset(0, (_bob.value - 0.5) * 14),
                            child: Text(widget.sentence.scene, style: const TextStyle(fontSize: 96)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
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
                      active: _phase == _Phase.yourTurn && i == _next,
                      child: WordTile(
                        width: size.width,
                        height: size.height,
                        text: i == 0 ? words[i].text[0].toUpperCase() + words[i].text.substring(1) : words[i].text,
                        color: _tileColor(i),
                        onTap: () => _tapWord(i),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 64,
            child: _phase == _Phase.done
                ? Wrap(
                    spacing: 16,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.replay_rounded),
                        label: const Text('Again'),
                        onPressed: _watch,
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Done'),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  )
                : null,
          ),
        ],
      ),
    );

    return IdleNudge(
      onIdle: () {
        if (_phase == _Phase.yourTurn) _app.say(Prompt.storyYourTurn);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Story ${widget.sentence.id}'),
          actions: const [HomeButton(), HelpButton()],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: content),
              if (_phase == _Phase.done) const Positioned.fill(child: Rockets()),
            ],
          ),
        ),
      ),
    );
  }

  Color _tileColor(int i) {
    const read = Color(0xFFFFF3C4);
    switch (_phase) {
      case _Phase.watch:
        if (_lit == i) return AppColors.hint;
        return _allLit ? read : Colors.white;
      case _Phase.yourTurn:
        return i < _next ? read : Colors.white;
      case _Phase.done:
        return AppColors.hint;
    }
  }
}
