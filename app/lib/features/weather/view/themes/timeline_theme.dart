import 'package:flutter/widgets.dart';

import '../../../../core/app_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/weather.dart';
import 'weather_icon.dart';
import 'weather_parts.dart';

/// One column of the timeline.
typedef _Moment = ({
  String label,
  double temperature,
  WeatherCondition condition,
  bool isDay,
});

/// How the temperature changes in the next hours.
class TimelineTheme extends StatelessWidget {
  const TimelineTheme(this.content, {super.key});

  static const _moments = 5;
  static const _hoursBetween = 3;

  final WeatherContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final weather = content.weather;
    final moments = <_Moment>[
      (
        label: l10n.now,
        temperature: weather.temperature,
        condition: weather.condition,
        isDay: weather.isDay,
      ),
      for (var i = 1; i < _moments; i++)
        if (weather.hours.elementAtOrNull(i * _hoursBetween - 1)
            case final hour?)
          (
            label: l10n.hourLabel(hour.time.hour),
            temperature: hour.temperature,
            condition: hour.condition,
            isDay: hour.isDay,
          ),
    ];

    return WeatherFrame(
      foreground: AppColors.text,
      background: const ColoredBox(color: AppColors.surface),
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: WeatherSummary(content, pinColor: AppColors.primary),
          ),
          Expanded(
            child: Column(
              spacing: 8,
              children: [
                Semantics(
                  label: [
                    for (final moment in moments)
                      '${moment.label}: ${moment.temperature.round()}°',
                  ].join(', '),
                  child: SizedBox(
                    height: 112,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _CurvePainter([
                        for (final moment in moments) moment.temperature,
                      ]),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (i, moment) in moments.indexed)
                      Expanded(child: _MomentLabel(moment, isNow: i == 0)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stands below its point of the curve.
class _MomentLabel extends StatelessWidget {
  const _MomentLabel(this.moment, {required this.isNow});

  final _Moment moment;
  final bool isNow;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 4,
    children: [
      WeatherIcon(
        moment.condition,
        isDay: moment.isDay,
        size: 28,
        color: AppColors.text,
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          moment.label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isNow ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    ],
  );
}

/// A smooth line through the temperatures. The highest is marked.
class _CurvePainter extends CustomPainter {
  const _CurvePainter(this.temperatures);

  final List<double> temperatures;

  @override
  void paint(Canvas canvas, Size size) {
    if (temperatures.length < 2) {
      return;
    }

    const top = 40.0, bottom = 28.0;
    // The labels below share the width evenly. The points are above their middle.
    final column = size.width / temperatures.length;
    final max = temperatures.reduce((a, b) => a > b ? a : b);
    final min = temperatures.reduce((a, b) => a < b ? a : b);
    // A small change must not look like a big one.
    final range = max - min < 4 ? 4.0 : max - min;
    final points = [
      for (final (i, temperature) in temperatures.indexed)
        Offset(
          column * (i + 0.5),
          top + (size.height - top - bottom) * (max - temperature) / range,
        ),
    ];

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1], to = points[i];
      final middle = (from.dx + to.dx) / 2;
      line.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }
    final area = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary.withValues(alpha: 0.35),
              AppColors.primary.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromLTRB(0, top, size.width, size.height)),
      )
      ..drawPath(
        line,
        Paint()
          ..color = AppColors.primary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );

    final highest = temperatures.indexOf(max);
    for (final (i, point) in points.indexed) {
      canvas.drawCircle(point, 5, Paint()..color = AppColors.primary);
      _paintLabel(
        canvas,
        '${temperatures[i].round()}°',
        point - const Offset(0, 22),
        isHighest: i == highest,
      );
    }
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    Offset center, {
    required bool isHighest,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: isHighest ? AppColors.background : AppColors.text,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    if (isHighest) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center,
            width: painter.width + 14,
            height: 24,
          ),
          const Radius.circular(12),
        ),
        Paint()..color = AppColors.primary,
      );
    }
    painter
      ..paint(canvas, center - Offset(painter.width / 2, painter.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(_CurvePainter old) => old.temperatures != temperatures;
}
