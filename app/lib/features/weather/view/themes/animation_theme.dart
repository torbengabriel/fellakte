import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../../../core/app_theme.dart';
import '../../model/weather.dart';
import 'sky.dart';
import 'weather_parts.dart';

/// A quiet, moving illustration of the weather.
class AnimationTheme extends StatefulWidget {
  const AnimationTheme(this.content, {super.key});

  final WeatherContent content;

  @override
  State<AnimationTheme> createState() => _AnimationThemeState();
}

class _AnimationThemeState extends State<AnimationTheme>
    with SingleTickerProviderStateMixin {
  late final _loop = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Some people get dizzy from movement and turn it off on their device.
    if (MediaQuery.disableAnimationsOf(context)) {
      _loop.stop();
    } else if (!_loop.isAnimating) {
      _loop.repeat();
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WeatherFrame(
    background: CustomPaint(
      painter: _ScenePainter(widget.content.weather, _loop),
    ),
    child: Align(
      alignment: Alignment.centerLeft,
      child: WeatherSummary(widget.content),
    ),
  );
}

/// Everything moves in whole cycles, so the end of the loop is not visible.
class _ScenePainter extends CustomPainter {
  _ScenePainter(this.weather, this.loop) : super(repaint: loop);

  static final _drops = Particle.scatter(34, seed: 3);
  static final _flakes = Particle.scatter(38, seed: 8);
  static final _stars = Particle.scatter(40, seed: 6);

  final Weather weather;
  final Animation<double> loop;

  /// Swings between -1 and 1, [cycles] times within the loop.
  double _swing(int cycles, [double phase = 0]) =>
      sin(2 * pi * (loop.value * cycles + phase));

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: weather.skyColors,
        ).createShader(bounds),
    );

    if (weather.isSkyVisible) {
      weather.isDay ? _paintSun(canvas, size) : _paintNight(canvas, size);
    }
    if (weather.condition == WeatherCondition.thunderstorm) {
      _paintLightning(canvas, size);
    }
    if (weather.hasRain) {
      _paintRain(canvas, size);
    }
    if (weather.hasSnow) {
      _paintSnow(canvas, size);
    }
    _paintHills(canvas, size);
    if (weather.hasClouds) {
      _paintClouds(canvas, size);
    }
    if (weather.condition == WeatherCondition.fog) {
      _paintFog(canvas, size);
    }
  }

  void _paintSun(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.76, size.height * 0.34);
    canvas.drawCircle(
      center,
      64 + 4 * _swing(4),
      Paint()
        ..color = const Color(0x59FFE08A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    final rays = Paint()
      ..color = const Color(0xCCFFE3A0)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final angle = 2 * pi * (i + loop.value * 2) / 12;
      canvas.drawLine(
        center + Offset.fromDirection(angle, 40),
        center + Offset.fromDirection(angle, i.isEven ? 54 : 48),
        rays,
      );
    }
    canvas.drawCircle(center, 30, Paint()..color = const Color(0xFFFFD35C));
  }

  void _paintNight(Canvas canvas, Size size) {
    for (final star in _stars) {
      final light =
          0.55 + 0.35 * _swing(4 + (star.size * 5).floor(), star.phase);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height * 0.7),
        0.6 + star.size,
        Paint()..color = Color.fromRGBO(255, 255, 255, light),
      );
    }
    final center = Offset(size.width * 0.78, size.height * 0.32);
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: 28)),
      Path()..addOval(
        Rect.fromCircle(center: center + const Offset(15, -9), radius: 24),
      ),
    );
    canvas.drawPath(moon, Paint()..color = const Color(0xFFF4F1DE));
  }

  void _paintClouds(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final isLight =
        weather.isDay && weather.condition != WeatherCondition.thunderstorm;
    final colors = isLight
        ? const [Color(0xFFF7FAFC), Color(0xFF9DB0C1)]
        : const [Color(0xFF8C99A8), Color(0xFF4B586A)];

    if (weather.condition == WeatherCondition.partlyCloudy) {
      _paintCloud(
        canvas,
        Offset(w * 0.86 + 8 * _swing(1), h * 0.62),
        0.8,
        colors,
      );
      return;
    }
    _paintCloud(canvas, Offset(w * 0.66 - 9 * _swing(1, 0.3), h * 0.4), 0.9, [
      for (final color in colors) color.withValues(alpha: 0.75),
    ]);
    _paintCloud(canvas, Offset(w * 0.9 + 8 * _swing(1), h * 0.46), 1.1, colors);
  }

  /// [bottom] is the middle of the lower edge.
  void _paintCloud(
    Canvas canvas,
    Offset bottom,
    double scale,
    List<Color> colors,
  ) {
    var cloud = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-62, -30, 62, 0),
          const Radius.circular(15),
        ),
      );
    for (final (x, y, radius) in const [
      (-32.0, -26.0, 20.0),
      (-4.0, -40.0, 29.0),
      (30.0, -28.0, 21.0),
    ]) {
      cloud = Path.combine(
        PathOperation.union,
        cloud,
        Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: radius)),
      );
    }

    canvas
      ..save()
      ..translate(bottom.dx, bottom.dy)
      ..scale(scale)
      ..drawPath(
        cloud,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ).createShader(cloud.getBounds()),
      )
      ..restore();
  }

  void _paintRain(Canvas canvas, Size size) {
    final count = weather.condition == WeatherCondition.drizzle ? 16 : 34;
    for (final drop in _drops.take(count)) {
      final progress =
          (loop.value * (22 + (drop.size * 10).floor()) + drop.y) % 1;
      final length = 10 + drop.size * 12;
      final start = Offset(
        size.width * (0.46 + 0.62 * drop.x) - 26 * progress,
        size.height * (0.38 + 0.8 * progress),
      );
      canvas.drawLine(
        start,
        start + Offset(-length * 0.38, length),
        Paint()
          ..color = Color.fromRGBO(255, 255, 255, 0.25 + 0.4 * drop.phase)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _paintSnow(Canvas canvas, Size size) {
    for (final flake in _flakes) {
      final progress =
          (loop.value * (3 + (flake.size * 3).floor()) + flake.y) % 1;
      canvas.drawCircle(
        Offset(
          size.width * (0.42 + 0.6 * flake.x) + 7 * _swing(5, flake.phase),
          size.height * (0.38 + 0.8 * progress),
        ),
        1.4 + flake.size * 2.2,
        Paint()..color = Color.fromRGBO(255, 255, 255, 0.6 + 0.4 * flake.phase),
      );
    }
  }

  void _paintLightning(Canvas canvas, Size size) {
    // Two short flashes in every loop, with a pause in between.
    final flash = [0.2, 0.68]
        .map((moment) => 1 - ((loop.value - moment).abs() / 0.012))
        .reduce(max)
        .clamp(0.15, 1.0);
    final top = Offset(size.width * 0.74, size.height * 0.42);
    canvas.drawPath(
      Path()
        ..moveTo(top.dx + 6, top.dy)
        ..lineTo(top.dx - 14, top.dy + 40)
        ..lineTo(top.dx + 2, top.dy + 40)
        ..lineTo(top.dx - 10, top.dy + 78)
        ..lineTo(top.dx + 20, top.dy + 30)
        ..lineTo(top.dx + 4, top.dy + 30)
        ..lineTo(top.dx + 18, top.dy)
        ..close(),
      Paint()..color = Color.fromRGBO(255, 214, 102, flash),
    );
  }

  void _paintFog(Canvas canvas, Size size) {
    for (final (i, y) in const [0.45, 0.62, 0.8].indexed) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            size.width * (0.7 + 0.08 * _swing(1, i / 3)),
            size.height * y,
          ),
          width: size.width * 0.75,
          height: 22,
        ),
        Paint()
          ..color = const Color(0x80FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
  }

  /// The red of the app, like a glow behind the hill.
  void _paintHills(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas.drawCircle(
      Offset(w * 0.95, h * 0.85),
      h * 0.36,
      Paint()
        ..color = AppColors.primary.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30),
    );
    final hill = Path()
      ..moveTo(w * 0.46, h)
      ..cubicTo(w * 0.62, h * 0.84, w * 0.7, h * 0.92, w * 0.78, h * 0.8)
      ..cubicTo(w * 0.86, h * 0.66, w * 0.94, h * 0.66, w, h * 0.7)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      hill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF58A86), AppColors.primary],
        ).createShader(hill.getBounds()),
    );
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.weather != weather;
}
