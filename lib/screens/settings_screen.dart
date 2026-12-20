import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../state/app_state.dart';
import '../widgets/nav_buttons.dart';
import 'avatar_screen.dart';
import 'help_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), actions: const [HomeButton(), HelpButton()]),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Voice', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          SegmentedButton<Voice>(
            segments: const [
              ButtonSegment(value: Voice.girl, label: Text('Girl'), icon: Icon(Icons.face_3_rounded)),
              ButtonSegment(value: Voice.boy, label: Text('Boy'), icon: Icon(Icons.face_rounded)),
            ],
            selected: {app.voice},
            onSelectionChanged: (v) async {
              await app.setVoice(v.first);
              app.sayWord('the'); // preview
            },
          ),
          const SizedBox(height: 28),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(radius: 28, backgroundImage: AssetImage(AssetPaths.avatar(app.avatar))),
            title: const Text('Change animal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarScreen())),
          ),
          const Divider(height: 40),
          OutlinedButton.icon(
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Reset progress'),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Reset all stars?'),
                  content: const Text('This clears progress on every sentence.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
                  ],
                ),
              );
              if (ok == true) await app.resetProgress();
            },
          ),
        ],
      ),
    );
  }
}
