import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/prompts.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';
import 'story_screen.dart';

/// The child's collection: one page per sentence. A story opens when its
/// sentence is won with 2 or more stars; tap it to watch it again.
class StoryBookScreen extends StatefulWidget {
  const StoryBookScreen({super.key});

  @override
  State<StoryBookScreen> createState() => _StoryBookScreenState();
}

class _StoryBookScreenState extends State<StoryBookScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = context.read<AppState>();
      if (app.stories.isNotEmpty) app.say(Prompt.storybook);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final sentences = app.curriculum.sentences;

    return Scaffold(
      appBar: AppBar(
        title: Text('My stories  ${app.stories.length} / ${sentences.length}'),
        actions: const [HomeButton(), HelpButton()],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 180,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
        ),
        itemCount: sentences.length,
        itemBuilder: (context, i) {
          final s = sentences[i];
          final open = app.hasStory(s.id);
          return Card(
            color: open ? Colors.white : AppColors.locked,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: open
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => StoryScreen(sentence: s)),
                      )
                  : app.audio.playLocked,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Center(
                        child: open
                            ? FittedBox(child: Text(s.scene, style: const TextStyle(fontSize: 56)))
                            : const Icon(Icons.lock_rounded, size: 44, color: Colors.white),
                      ),
                    ),
                    Text(
                      '${s.id}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: open ? AppColors.ink : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
