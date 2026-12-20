import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/nav_buttons.dart';
import 'help_screen.dart';

/// Pick an animal. Shown on first launch and from Settings.
class AvatarScreen extends StatelessWidget {
  const AvatarScreen({super.key, this.firstRun = false});
  final bool firstRun;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pick your animal'),
        automaticallyImplyLeading: !firstRun,
        actions: [if (!firstRun) const HomeButton(), const HelpButton()],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 140,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
        ),
        itemCount: AssetPaths.avatarCount,
        itemBuilder: (context, i) {
          final selected = app.avatar == i;
          return GestureDetector(
            onTap: () async {
              await app.setAvatar(i);
              // On first run, main.dart swaps to HomeScreen automatically.
              if (!firstRun && context.mounted) Navigator.pop(context);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 6,
                ),
              ),
              child: ClipOval(child: Image.asset(AssetPaths.avatar(i))),
            ),
          );
        },
      ),
    );
  }
}
