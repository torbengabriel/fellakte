import 'dart:math';

import 'package:flutter/widgets.dart';

import '../../../../core/app_theme.dart';
import '../../model/weather.dart';

/// The weather as a line drawing, with rain and snow in the accent color.
class WeatherIcon extends StatelessWidget {
  const WeatherIcon(
    this.condition, {
    super.key,
    required this.isDay,
    required this.size,
    required this.color,
  });

  final WeatherCondition condition;
  final bool isDay;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _WeatherIconPainter(condition, isDay: isDay, color: color),
  );
}

/// Draws in a square of 24 by 24 units.
class _WeatherIconPainter extends CustomPainter {
  const _WeatherIconPainter(
    this.condition, {
    required this.isDay,
    required this.color,
  });

  static const _sunColor = Color(0xFFFFB300);

  final WeatherCondition condition;
  final bool isDay;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);

    switch (condition) {
      case WeatherCondition.clear:
        isDay
            ? _paintSun(canvas, const Offset(12, 12), 4.6)
            : _paintMoon(canvas, const Offset(12, 12), 8);
      case WeatherCondition.partlyCloudy:
        // In a layer of its own, so that the cloud hides only the sun and not
        // what is behind the icon.
        canvas.saveLayer(null, Paint());
        isDay
            ? _paintSun(canvas, const Offset(16.5, 8), 3)
            : _paintMoon(canvas, const Offset(17, 7), 4.5);
        _paintCloud(canvas, bottom: 19, hidesBackground: true);
        canvas.restore();
      case WeatherCondition.cloudy || WeatherCondition.unknown:
        _paintCloud(canvas, bottom: 18);
      case WeatherCondition.fog:
        _paintCloud(canvas, bottom: 14);
        _paintLines(canvas, const [
          (Offset(4, 17.5), Offset(20, 17.5)),
          (Offset(7, 21), Offset(17, 21)),
        ], _stroke(color));
      case WeatherCondition.drizzle:
        _paintCloud(canvas, bottom: 15, isOpen: true);
        _paintFalling(canvas, const [9, 14.5], length: 3);
      case WeatherCondition.rain:
        _paintCloud(canvas, bottom: 15, isOpen: true);
        _paintFalling(canvas, const [8, 12, 16], length: 6.5);
      case WeatherCondition.freezingRain:
        _paintCloud(canvas, bottom: 15, isOpen: true);
        _paintFalling(canvas, const [8, 16], length: 6.5);
        _paintFlake(canvas, const Offset(11.5, 18));
      case WeatherCondition.snow:
        _paintCloud(canvas, bottom: 15, isOpen: true);
        for (final center in const [
          Offset(8, 17),
          Offset(12, 20.5),
          Offset(16, 17),
        ]) {
          _paintFlake(canvas, center);
        }
      case WeatherCondition.thunderstorm:
        _paintCloud(canvas, bottom: 15, isOpen: true);
        canvas.drawPath(
          Path()
            ..moveTo(12.8, 12)
            ..lineTo(9.8, 17)
            ..lineTo(13.2, 17)
            ..lineTo(10.8, 21.8),
          _stroke(AppColors.primary),
        );
    }
  }

  static Paint _stroke(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _paintLines(Canvas canvas, List<(Offset, Offset)> lines, Paint paint) {
    for (final (start, end) in lines) {
      canvas.drawLine(start, end, paint);
    }
  }

  /// With [isOpen] there is a gap at the bottom, where something falls out.
  void _paintCloud(
    Canvas canvas, {
    required double bottom,
    bool isOpen = false,
    bool hidesBackground = false,
  }) {
    final path = Path()
      ..moveTo(6.2, bottom)
      ..arcToPoint(Offset(6.6, bottom - 8), radius: const Radius.circular(4))
      ..arcToPoint(Offset(17, bottom - 8.2), radius: const Radius.circular(5.6))
      ..arcToPoint(Offset(17.8, bottom), radius: const Radius.circular(4.1));

    if (hidesBackground) {
      canvas
        ..saveLayer(null, Paint()..blendMode = BlendMode.dstOut)
        ..drawPath(
          Path.from(path)..close(),
          Paint()..color = const Color(0xFF000000),
        )
        ..restore();
    }
    canvas.drawPath(isOpen ? path : (path..close()), _stroke(color));
  }

  void _paintFalling(
    Canvas canvas,
    List<double> positions, {
    required double length,
  }) => _paintLines(canvas, [
    for (final x in positions)
      (Offset(x + 1, 14.5), Offset(x + 1 - length * 0.35, 14.5 + length)),
  ], _stroke(AppColors.primary));

  void _paintFlake(Canvas canvas, Offset center) => _paintLines(canvas, [
    for (var i = 0; i < 3; i++)
      (
        center + Offset.fromDirection(i * pi / 3, 1.6),
        center - Offset.fromDirection(i * pi / 3, 1.6),
      ),
  ], _stroke(AppColors.primary)..strokeWidth = 1.1);

  void _paintSun(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = _sunColor);
    _paintLines(canvas, [
      for (var i = 0; i < 8; i++)
        (
          center + Offset.fromDirection(i * pi / 4, radius * 1.45),
          center + Offset.fromDirection(i * pi / 4, radius * 1.9),
        ),
    ], _stroke(_sunColor));
  }

  void _paintMoon(Canvas canvas, Offset center, double radius) {
    final moon = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Path()..addOval(
        Rect.fromCircle(
          center: center + Offset(radius * 0.55, -radius * 0.35),
          radius: radius * 0.85,
        ),
      ),
    );
    canvas.drawPath(moon, _stroke(color));
  }

  @override
  bool shouldRepaint(_WeatherIconPainter old) =>
      old.condition != condition || old.isDay != isDay || old.color != color;
}
