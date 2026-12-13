import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/avatar_screen.dart';
import 'screens/home_screen.dart';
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
          // First launch: pick an avatar, then straight to the sentences.
          return app.hasAvatar ? const HomeScreen() : const AvatarScreen(firstRun: true);
        },
      ),
    );
  }
}
