import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/players_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: const AmagamaApp(),
    ),
  );
}

class AmagamaApp extends StatelessWidget {
  const AmagamaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amagama',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: Consumer<AppState>(
        builder: (context, app, _) {
          if (!app.ready) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (app.hasPlayer) return const HomeScreen();
          // Nobody chosen yet: first child adds themselves; otherwise pick.
          return app.players.isEmpty ? const NewPlayerScreen() : const PlayersScreen();
        },
      ),
    );
  }
}
