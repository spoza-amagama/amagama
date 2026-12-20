import 'dart:math';

import 'package:flutter/material.dart';

/// Simple fireworks drawn on top of a screen. No package needed.
/// Bursts go off at random points for [duration], then stop.
/// Taps pass straight through to the buttons underneath.
class Fireworks extends StatefulWidget {
  const Fireworks({super.key, this.duration = const Duration(seconds: 5)});
  final Duration duration;

  @override
  State<Fireworks> createState() => _FireworksState();
}

class _Burst {
  _Burst(this.origin, this.start, this.color, this.speeds, this.angles);
  final Offset origin; // 0–1 of the screen size
  final double start; // seconds since the show began
  final Color color;
  final List<double> speeds;
  final List<double> angles;
}

class _FireworksState extends State<Fireworks> with SingleTickerProviderStateMixin {
  static const _life = 1.6; // seconds each burst lasts
  static const _colors = [
    Color(0xFFFFC107), Color(0xFFE91E63), Color(0xFF2196F3),
    Color(0xFF4CAF50), Color(0xFFFF5722), Color(0xFF9C27B0),
  ];

  final _rand = Random();
  late final AnimationController _c;
  final List<_Burst> _bursts = [];
  double _nextAt = 0;

  @override
  void initState() {
    super.initState();
    final total = widget.duration.inMilliseconds / 1000 + _life;
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: (total * 1000).round()))
      ..addListener(_tick)
      ..forward();
  }

  double get _t => _c.value * _c.duration!.inMilliseconds / 1000;

  void _tick() {
    final showFor = widget.duration.inMilliseconds / 1000;
    while (_nextAt <= _t && _nextAt < showFor) {
      const n = 28;
      _bursts.add(_Burst(
        Offset(0.15 + _rand.nextDouble() * 0.7, 0.1 + _rand.nextDouble() * 0.45),
        _nextAt,
        _colors[_rand.nextInt(_colors.length)],
        List.generate(n, (_) => 120 + _rand.nextDouble() * 140),
        List.generate(n, (i) => i * 2 * pi / n + _rand.nextDouble() * 0.2),
      ));
      _nextAt += 0.35 + _rand.nextDouble() * 0.4;
    }
    _bursts.removeWhere((b) => _t - b.start > _life);
    setState(() {});
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(size: Size.infinite, painter: _Painter(_bursts, _t)),
      );
}

class _Painter extends CustomPainter {
  _Painter(this.bursts, this.t);
  final List<_Burst> bursts;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const life = _FireworksState._life;
    final paint = Paint();
    for (final b in bursts) {
      final age = t - b.start;
      if (age < 0) continue;
      final fade = (1 - age / life).clamp(0.0, 1.0);
      final o = Offset(b.origin.dx * size.width, b.origin.dy * size.height);
      paint.color = b.color.withAlpha((fade * 255).round());
      for (var i = 0; i < b.speeds.length; i++) {
        // Outward speed slows over time; gravity pulls sparks down.
        final d = b.speeds[i] * (1 - exp(-2.5 * age)) / 2.5;
        final p = o + Offset(cos(b.angles[i]) * d, sin(b.angles[i]) * d + 60 * age * age);
        canvas.drawCircle(p, 3.5 * fade + 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}
