import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';
import 'learn_screen.dart';
import 'settings_screen.dart';

/// Level select: one tile per sentence. Locked until the previous one has a star.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final sentences = app.curriculum.sentences;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: CircleAvatar(backgroundImage: AssetImage(AssetPaths.avatar(app.avatar))),
        ),
        title: const Text('Amagama'),
        actions: [
          // Stars won out of stars possible (3 per game played).
          Center(
            child: Text(
              app.possibleStars == 0 ? '0 ' : '${app.totalStars} / ${app.possibleStars} ',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          const Icon(Icons.star_rounded, color: AppColors.star),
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
                  : app.audio.playLocked,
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
    );
  }
}
