import 'dart:math';

import 'package:flutter/material.dart';

/// Cartoon rockets that blast off from the bottom of the screen and fly
/// out of the top, leaving a sparkly trail. Drawn in code, no package.
/// New rockets launch for [duration]; taps pass through to the buttons.
class Rockets extends StatefulWidget {
  const Rockets({super.key, this.duration = const Duration(seconds: 5)});
  final Duration duration;

  @override
  State<Rockets> createState() => _RocketsState();
}

class _Rocket {
  _Rocket(this.x, this.start, this.speed, this.sway, this.phase, this.color, this.scale);
  final double x; // 0–1 of screen width
  final double start; // seconds since the show began
  final double speed; // points per second
  final double sway; // side-to-side wobble, points
  final double phase;
  final Color color;
  final double scale;
}

class _RocketsState extends State<Rockets> with SingleTickerProviderStateMixin {
  static const _flight = 3.0; // seconds allowed to leave the screen
  static const _colors = [
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFF8E24AA),
    Color(0xFFFB8C00),
    Color(0xFF00ACC1),
  ];

  final _rand = Random();
  late final AnimationController _c;
  final List<_Rocket> _rockets = [];
  double _nextAt = 0;

  @override
  void initState() {
    super.initState();
    final total = widget.duration.inMilliseconds / 1000 + _flight;
    _c = AnimationController(vsync: this, duration: Duration(milliseconds: (total * 1000).round()))
      ..addListener(_tick)
      ..forward();
  }

  double get _t => _c.value * _c.duration!.inMilliseconds / 1000;

  void _tick() {
    final launchFor = widget.duration.inMilliseconds / 1000;
    while (_nextAt <= _t && _nextAt < launchFor) {
      _rockets.add(_Rocket(
        0.1 + _rand.nextDouble() * 0.8,
        _nextAt,
        320 + _rand.nextDouble() * 220,
        10 + _rand.nextDouble() * 20,
        _rand.nextDouble() * pi * 2,
        _colors[_rand.nextInt(_colors.length)],
        1.2 + _rand.nextDouble() * 0.6,
      ));
      _nextAt += 0.3 + _rand.nextDouble() * 0.4;
    }
    _rockets.removeWhere((r) => _t - r.start > _flight);
    setState(() {});
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(size: Size.infinite, painter: _Painter(_rockets, _t)),
      );
}

class _Painter extends CustomPainter {
  _Painter(this.rockets, this.t);
  final List<_Rocket> rockets;
  final double t;

  // Where a rocket is [age] seconds after launch, and which way it points.
  (Offset, double) _pose(_Rocket r, double age, Size size) {
    // Starts just below the screen and speeds up a little as it climbs.
    final y = size.height + 60 - (r.speed * age + 60 * age * age);
    final x = r.x * size.width + sin(age * 3 + r.phase) * r.sway;
    final dx = cos(age * 3 + r.phase) * r.sway * 3; // sideways speed
    final dy = r.speed + 120 * age; // upward speed
    return (Offset(x, y), atan2(dx, dy));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final r in rockets) {
      final age = t - r.start;
      if (age < 0) continue;

      // Sparkly trail: points along the path it has just flown.
      for (var i = 1; i <= 14; i++) {
        final back = age - i * 0.03;
        if (back < 0) break;
        final (p, _) = _pose(r, back, size);
        final fade = 1 - i / 15;
        paint.color = (i.isEven ? const Color(0xFFFFD54F) : const Color(0xFFFF8A65)).withAlpha((fade * 220).round());
        canvas.drawCircle(p + Offset(sin(i * 1.7) * 4, 0), (4 - i * 0.2) * r.scale, paint);
      }

      final (pos, tilt) = _pose(r, age, size);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(tilt);
      canvas.scale(r.scale);
      _drawRocket(canvas, r.color, age);
      canvas.restore();
    }
  }

  // A rocket pointing up, centred on its middle (about 20 wide, 56 tall).
  void _drawRocket(Canvas canvas, Color body, double age) {
    final p = Paint();

    // Flame, flickering.
    final flicker = 1 + 0.25 * sin(age * 40);
    p.color = const Color(0xFFFF7043);
    canvas.drawPath(
      Path()
        ..moveTo(-7, 20)
        ..quadraticBezierTo(0, 20 + 22 * flicker, 7, 20)
        ..close(),
      p,
    );
    p.color = const Color(0xFFFFEB3B);
    canvas.drawPath(
      Path()
        ..moveTo(-4, 20)
        ..quadraticBezierTo(0, 20 + 13 * flicker, 4, 20)
        ..close(),
      p,
    );

    // Fins.
    p.color = const Color(0xFFD32F2F);
    canvas.drawPath(
        Path()
          ..moveTo(-10, 8)
          ..lineTo(-18, 22)
          ..lineTo(-10, 20)
          ..close(),
        p);
    canvas.drawPath(
        Path()
          ..moveTo(10, 8)
          ..lineTo(18, 22)
          ..lineTo(10, 20)
          ..close(),
        p);

    // Body.
    p.color = body;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTRB(-10, -16, 10, 22), const Radius.circular(6)),
      p,
    );

    // Nose cone.
    p.color = Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(-10, -14)
        ..quadraticBezierTo(0, -40, 10, -14)
        ..close(),
      p,
    );

    // Window.
    p.color = Colors.white;
    canvas.drawCircle(const Offset(0, -2), 6, p);
    p.color = const Color(0xFF81D4FA);
    canvas.drawCircle(const Offset(0, -2), 4, p);
  }

  @override
  bool shouldRepaint(_Painter old) => true;
}
