import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Goes straight back to the first screen (the sentence grid).
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
        icon: const Icon(Icons.home_rounded),
        tooltip: 'Home',
        onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
      );
}

/// Closes the app, after a grown-up confirms.
///
/// Android only. Apple does not allow iPhone/iPad apps to close themselves
/// (apps that do are rejected from the App Store), so on iOS this button is
/// not shown and the child leaves with the Home gesture as usual.
class ExitButton extends StatelessWidget {
  const ExitButton({super.key});

  static bool get supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Widget build(BuildContext context) {
    if (!supported) return const SizedBox.shrink();
    return IconButton(
      icon: const Icon(Icons.exit_to_app_rounded),
      tooltip: 'Exit',
      onPressed: () async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Leave Amagama?'),
            content: const Text('Your stars are saved.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Stay')),
              TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Exit')),
            ],
          ),
        );
        if (ok == true) await SystemNavigator.pop();
      },
    );
  }
}
