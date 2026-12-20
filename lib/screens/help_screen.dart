import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_buttons.dart';

/// The ? button shown in the top bar of every screen.
class HelpButton extends StatelessWidget {
  const HelpButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.help_outline_rounded),
        tooltip: 'How to play',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HelpScreen()),
        ),
      );
}

/// "How to play" – opened from the ? button on every screen.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('How to play'), actions: const [HomeButton()]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: const [
              _Step(
                icon: Icons.people_alt_rounded,
                title: "Who's playing?",
                body: 'Tap your name to play. New here? Tap Add player, '
                    'type your name and pick an animal. '
                    'Tap your animal at the top to change player.',
              ),
              _Step(
                icon: Icons.grid_view_rounded,
                title: 'Choose a sentence',
                body: 'There are 20 sentences. Start with number 1. '
                    'Locked ones open when you win a star on the one before. '
                    'Amagama says what to do on every screen.',
              ),
              _Step(
                icon: Icons.touch_app_rounded,
                title: 'Learn',
                body: 'Listen to the sentence. Tap each word to hear it. '
                    'Tap the speaker to hear the sentence again. '
                    'When you have tapped every word, press Play.',
              ),
              _Step(
                icon: Icons.hearing_rounded,
                title: 'Play',
                body: 'Listen to the word, then tap the matching card. '
                    'Green means right! A wrong card wiggles – listen and try again. '
                    'After two tries, the right card glows to help you. '
                    'Words you find tricky come back for more practice.',
              ),
              _Step(
                icon: Icons.star_rounded,
                title: 'Win stars',
                body: 'Get it right first time to score.',
                trailing: _StarTable(),
              ),
              _Step(
                icon: Icons.auto_stories_rounded,
                title: 'Stories',
                body: 'Win 2 or 3 stars to open a story. Your animal stars in it! '
                    'Watch and listen, then read it yourself. '
                    'Tap the book at the top to see all your stories.',
              ),
              _Step(
                icon: Icons.replay_rounded,
                title: 'Play again',
                body: 'Replay any sentence to try again. '
                    'Your new score takes the place of the old one.',
              ),
              _Step(
                icon: Icons.home_rounded,
                title: 'Go home',
                body: 'Tap the house at the top to go back to the sentences.',
              ),
              _Step(
                icon: Icons.settings_rounded,
                title: 'For grown-ups',
                body: 'The cog opens Settings: choose a boy or girl voice, '
                    'turn spoken help on or off, change the animal, or reset progress.',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.body, this.trailing});

  final IconData icon;
  final String title;
  final String body;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.ink,
              child: Icon(icon, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(body, style: const TextStyle(fontSize: 18, height: 1.3)),
                  if (trailing != null) ...[const SizedBox(height: 10), trailing!],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarTable extends StatelessWidget {
  const _StarTable();

  @override
  Widget build(BuildContext context) {
    const rows = [(3, 'Nearly all right'), (2, 'Most right'), (1, 'Half right')];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (stars, label) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                StarRow(stars: stars, size: 24),
                const SizedBox(width: 12),
                Text(label, style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
      ],
    );
  }
}
