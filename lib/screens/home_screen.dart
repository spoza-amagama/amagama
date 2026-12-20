import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../models/prompts.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/idle_nudge.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';
import 'learn_screen.dart';
import 'players_screen.dart';
import 'settings_screen.dart';
import 'story_book_screen.dart';

/// Level select: one tile per sentence. Locked until the previous one has a star.
/// Spoken: "Tap a number to choose a sentence" on arrival and once more if idle.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().say(Prompt.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final sentences = app.curriculum.sentences;
    final storyCount = app.stories.length;

    return IdleNudge(
      maxNudges: 1,
      onIdle: () => app.say(Prompt.home),
      child: Scaffold(
        appBar: AppBar(
          // A taller bar so the player's animal can be big. Tap it to change player.
          toolbarHeight: 84,
          leadingWidth: 92,
          leading: Padding(
            padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlayersScreen()),
              ),
              child: CircleAvatar(
                radius: 38,
                backgroundImage: AssetImage(AssetPaths.avatar(app.avatar)),
              ),
            ),
          ),
          title: Text(app.player!.name),
          actions: [
            IconButton(
              tooltip: 'My stories',
              icon: Badge(
                isLabelVisible: storyCount > 0,
                label: Text('$storyCount'),
                child: const Icon(Icons.auto_stories_rounded),
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StoryBookScreen()),
              ),
            ),
            const HelpButton(),
            IconButton(
              icon: const Icon(Icons.settings_rounded),
              tooltip: 'Grown-ups',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
            const ExitButton(),
          ],
        ),
        body: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 160,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
          ),
          itemCount: sentences.length,
          itemBuilder: (context, i) {
            final s = sentences[i];
            final unlocked = app.isUnlocked(s.id);
            return Card(
              color: unlocked ? Colors.white : AppColors.locked,
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: unlocked
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => LearnScreen(sentence: s)),
                        )
                    : () {
                        app.audio.playLocked();
                        app.say(Prompt.locked);
                      },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    unlocked
                        ? Text('${s.id}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800))
                        : const Icon(Icons.lock_rounded, size: 40, color: Colors.white),
                    const SizedBox(height: 6),
                    StarRow(stars: app.starsFor(s.id)),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
