import 'dart:async';

import 'package:flutter/material.dart';

/// Calls [onIdle] when nobody has touched the screen for [after], up to
/// [maxNudges] times in a row. Any touch resets the count. Only nudges
/// while its screen is the one on top.
class IdleNudge extends StatefulWidget {
  const IdleNudge({
    super.key,
    required this.child,
    required this.onIdle,
    this.after = const Duration(seconds: 8),
    this.maxNudges = 3,
  });

  final Widget child;
  final VoidCallback onIdle;
  final Duration after;
  final int maxNudges;

  @override
  State<IdleNudge> createState() => _IdleNudgeState();
}

class _IdleNudgeState extends State<IdleNudge> {
  Timer? _timer;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    if (_count >= widget.maxNudges) return;
    _timer = Timer(widget.after, () {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent ?? true) {
        _count++;
        widget.onIdle();
      }
      _restart();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) {
          _count = 0;
          _restart();
        },
        child: widget.child,
      );
}
