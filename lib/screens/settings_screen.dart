import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../models/player.dart';
import '../state/app_state.dart';
import '../widgets/nav_buttons.dart';
import 'avatar_screen.dart';
import 'help_screen.dart';

/// Settings for the current player.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final player = app.player;
    if (player == null) return const SizedBox.shrink(); // just deleted; leaving
    const heading = TextStyle(fontSize: 20, fontWeight: FontWeight.w800);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), actions: const [HomeButton(), HelpButton()]),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Player: ${player.name}', style: heading),
          const SizedBox(height: 4),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(radius: 28, child: Icon(Icons.edit_rounded)),
            title: const Text('Change name', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _rename(context, app, player),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(radius: 28, backgroundImage: AssetImage(AssetPaths.avatar(app.avatar))),
            title: const Text('Change animal', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AvatarScreen())),
          ),
          const SizedBox(height: 20),
          const Text('Voice', style: heading),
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
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Spoken help', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            subtitle: const Text('Says what to do on each screen, for children who are not reading yet.'),
            value: app.spokenHelp,
            onChanged: app.setSpokenHelp,
          ),
          const Divider(height: 40),
          OutlinedButton.icon(
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text("Reset ${player.name}'s stars"),
            onPressed: () async {
              final ok = await _confirm(
                context,
                title: "Reset ${player.name}'s stars?",
                body: "This clears ${player.name}'s progress on every sentence. "
                    'Other players are not affected.',
                action: 'Reset',
              );
              if (ok) await app.resetProgress();
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.person_remove_rounded),
            label: Text('Remove ${player.name}'),
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade700),
            onPressed: () async {
              final ok = await _confirm(
                context,
                title: 'Remove ${player.name}?',
                body: '${player.name} and all their stars will be deleted. This cannot be undone.',
                action: 'Remove',
              );
              if (!ok) return;
              await app.deletePlayer(player.id);
              // Back to the start, which now asks "Who's playing?".
              if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        ],
      ),
    );
  }

  static Future<bool> _confirm(BuildContext context,
      {required String title, required String body, required String action}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text(action)),
        ],
      ),
    );
    return ok == true;
  }

  static Future<void> _rename(BuildContext context, AppState app, Player player) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(app: app, player: player),
    );
    if (name != null) await app.renamePlayer(name);
  }
}

/// The dialog owns its text controller and disposes it only when the dialog
/// itself is gone (after its closing animation), so nothing touches a
/// disposed controller.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.app, required this.player});
  final AppState app;
  final Player player;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.player.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final problem = widget.app.nameProblem(_controller.text, exceptId: widget.player.id);
    return AlertDialog(
      title: const Text('Change name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: Player.maxNameLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(errorText: problem),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: problem == null ? () => Navigator.pop(context, _controller.text) : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
