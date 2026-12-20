import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/asset_paths.dart';
import '../models/player.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'help_screen.dart';

/// "Who's playing?" – one card per child, plus Add player.
/// Shown at start-up when no one is chosen, and from the animal on Home.
class PlayersScreen extends StatelessWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final players = app.players;
    final canGoBack = Navigator.of(context).canPop();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Who's playing?"),
        automaticallyImplyLeading: canGoBack,
        actions: const [HelpButton()],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 170,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: players.length + 1,
        itemBuilder: (context, i) {
          if (i == players.length) {
            return _Card(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NewPlayerScreen()),
              ),
              picture: const CircleAvatar(
                radius: 48,
                backgroundColor: AppColors.primary,
                child: Icon(Icons.add_rounded, size: 56, color: AppColors.ink),
              ),
              label: 'Add player',
            );
          }
          final p = players[i];
          return _Card(
            selected: p.id == app.player?.id,
            onTap: () async {
              await app.switchPlayer(p.id);
              if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
            },
            picture: CircleAvatar(radius: 48, backgroundImage: AssetImage(AssetPaths.avatar(p.avatar))),
            label: p.name,
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.onTap, required this.picture, required this.label, this.selected = false});
  final VoidCallback onTap;
  final Widget picture;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: selected ? AppColors.primary : Colors.transparent, width: 5),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              picture,
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Add a child: type a name, pick an animal, go.
class NewPlayerScreen extends StatefulWidget {
  const NewPlayerScreen({super.key});

  @override
  State<NewPlayerScreen> createState() => _NewPlayerScreenState();
}

class _NewPlayerScreenState extends State<NewPlayerScreen> {
  final _name = TextEditingController();
  int? _avatar;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final problem = _name.text.isEmpty ? null : app.nameProblem(_name.text);
    final ready = _name.text.trim().isNotEmpty && problem == null && _avatar != null;

    return Scaffold(
      appBar: AppBar(title: const Text('New player'), actions: const [HelpButton()]),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: TextField(
                controller: _name,
                autofocus: true,
                maxLength: Player.maxNameLength,
                textCapitalization: TextCapitalization.words,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                decoration: InputDecoration(
                  labelText: "What's your name?",
                  errorText: problem,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 4, bottom: 4),
              child: Text('Pick your animal', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 110,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: AssetPaths.avatarCount,
                itemBuilder: (context, i) => GestureDetector(
                  onTap: () => setState(() => _avatar = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _avatar == i ? AppColors.primary : Colors.transparent,
                        width: 5,
                      ),
                    ),
                    child: ClipOval(child: Image.asset(AssetPaths.avatar(i))),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.play_arrow_rounded, size: 32),
                label: const Text("Let's go!"),
                onPressed: ready
                    ? () async {
                        await app.addPlayer(_name.text, _avatar!);
                        if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
