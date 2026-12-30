import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../model/weather.dart';
import '../weather_labels.dart';
import 'sky.dart';
import 'weather_icon.dart';
import 'weather_parts.dart';

/// An atmospheric picture that fits the weather, with the details below.
class PanoramaTheme extends StatelessWidget {
  const PanoramaTheme(this.content, {super.key});

  final WeatherContent content;

  @override
  Widget build(BuildContext context) {
    final weather = content.weather;

    return WeatherFrame(
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      background: CustomPaint(painter: _PanoramaPainter(weather)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Flexible(child: WeatherSummary(content)),
                // A clear sky already shows the sun or the moon.
                if (weather.condition != WeatherCondition.clear) ...[
                  const SizedBox(width: 16),
                  WeatherIcon(
                    weather.condition,
                    isDay: weather.isDay,
                    size: 60,
                    color: Colors.white,
                  ),
                ],
              ],
            ),
          ),
          if (weather.today case final today?)
            _DetailBar(weather: weather, today: today),
        ],
      ),
    );
  }
}

/// Rain, wind and sun side by side.
class _DetailBar extends StatelessWidget {
  const _DetailBar({required this.weather, required this.today});

  final Weather weather;
  final DailyWeather today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final format = DateFormat.Hm(l10n.localeName);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x40FFFFFF)),
      ),
      child: Row(
        children: [
          _Detail(Icons.water_drop_outlined, [
            if (today.precipitationProbability case final probability?)
              '$probability %',
            l10n.precipitationAmount(today.precipitation),
          ]),
          _Detail(Icons.air, [
            l10n.windSpeed(weather.windSpeed.round()),
            l10n.windDirectionLabel(weather.windDirection),
          ]),
          if ((today.sunrise, today.sunset) case (
            final sunrise?,
            final sunset?,
          ))
            _Detail(Icons.wb_twilight, [
              format.format(sunrise),
              format.format(sunset),
            ]),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.icon, this.lines);

  final IconData icon;
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Expanded(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        spacing: 8,
        children: [
          Icon(icon, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, line) in lines.indexed)
                Text(
                  line,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Looks through a window: blurred lights outside, and what the weather leaves
/// on the glass.
class _PanoramaPainter extends CustomPainter {
  _PanoramaPainter(this.weather);

  static final _drops = Particle.scatter(110, seed: 4);
  static final _flakes = Particle.scatter(70, seed: 9);
  static final _stars = Particle.scatter(60, seed: 5);

  final Weather weather;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: weather.hasRain
              ? const [Color(0xFF3D4B59), Color(0xFF1A2027)]
              : weather.skyColors,
        ).createShader(bounds),
    );

    if (weather.isSkyVisible) {
      weather.isDay ? _paintSun(canvas, size) : _paintNight(canvas, size);
    }
    if (weather.hasClouds) {
      _paintClouds(canvas, size);
    }
    if (weather.hasRain) {
      _paintLights(canvas, size);
      _paintDrops(canvas, size);
    }
    if (weather.hasSnow) {
      _paintFlakes(canvas, size);
    }

    // Keeps the text on the left easy to read.
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x8C0E1318), Color(0x000E1318)],
          stops: [0, 0.75],
        ).createShader(bounds),
    );
  }

  static Paint _blurred(Color color, double sigma) => Paint()
    ..color = color
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  void _paintLights(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas
      ..drawCircle(
        Offset(w * 0.72, h * 0.18),
        h * 0.3,
        _blurred(const Color(0x66B9CEDF), 34),
      )
      ..drawCircle(
        Offset(w * 0.94, h * 0.42),
        h * 0.14,
        _blurred(const Color(0xE6FF3B36), 12),
      )
      ..drawCircle(
        Offset(w * 0.86, h * 0.52),
        h * 0.08,
        _blurred(const Color(0x99FF6B5E), 9),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.62, h * 0.66),
          width: w * 0.26,
          height: h * 0.14,
        ),
        _blurred(const Color(0xB3F2504B), 14),
      )
      ..drawCircle(
        Offset(w * 0.48, h * 0.4),
        h * 0.05,
        _blurred(const Color(0x80FFD9A0), 8),
      );
  }

  void _paintDrops(Canvas canvas, Size size) {
    for (final drop in _drops) {
      // More and larger drops on the right, where there is no text.
      final x = 1 - drop.x * drop.x * 0.85;
      final radius = 1.2 + drop.size * drop.size * 5;
      final center = Offset(x * size.width, drop.y * size.height);
      final body = Rect.fromCenter(
        center: center,
        width: radius * 1.8,
        height: radius * (2 + drop.phase * 0.8),
      );

      if (drop.phase > 0.9) {
        // It has run down the glass.
        canvas.drawLine(
          center,
          center - Offset(0, 24 + drop.size * 50),
          _blurred(const Color(0x33FFFFFF), 1.5)..strokeWidth = radius,
        );
      }
      canvas
        ..drawOval(
          body,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xA6101820), Color(0x80D7E4EE)],
            ).createShader(body),
        )
        ..drawCircle(
          center + Offset(-radius * 0.3, -radius * 0.45),
          radius * 0.24,
          Paint()..color = const Color(0xD9FFFFFF),
        );
    }
  }

  void _paintFlakes(Canvas canvas, Size size) {
    for (final flake in _flakes) {
      canvas.drawCircle(
        Offset(flake.x * size.width, flake.y * size.height),
        1 + flake.size * 5,
        _blurred(
          Color.fromRGBO(255, 255, 255, 0.35 + 0.5 * flake.phase),
          0.5 + flake.size * 3,
        ),
      );
    }
  }

  void _paintClouds(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final color = weather.isDay && !weather.hasRain
        ? const Color(0x73FFFFFF)
        : const Color(0x40B8C4D0);
    for (final (x, y, width) in const [
      (0.62, 0.2, 0.5),
      (0.92, 0.12, 0.5),
      (0.82, 0.42, 0.55),
      (0.4, 0.06, 0.4),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * y),
          width: w * width,
          height: h * 0.24,
        ),
        _blurred(color, 20),
      );
    }
  }

  void _paintSun(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.82, size.height * 0.24);
    canvas
      ..drawCircle(center, 90, _blurred(const Color(0x80FFD98A), 40))
      ..drawCircle(center, 34, _blurred(const Color(0xFFFFE7B0), 14))
      ..drawCircle(center, 22, Paint()..color = const Color(0xFFFFF6DE));
    // Reflections in the glass, on a line from the sun.
    for (final (distance, radius) in const [
      (70.0, 9.0),
      (110.0, 16.0),
      (165.0, 7.0),
    ]) {
      canvas.drawCircle(
        center + Offset(-distance, distance * 0.62),
        radius,
        Paint()..color = const Color(0x2EFFFFFF),
      );
    }
  }

  void _paintNight(Canvas canvas, Size size) {
    for (final star in _stars) {
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height * 0.75),
        0.5 + star.size,
        Paint()..color = Color.fromRGBO(255, 255, 255, 0.3 + 0.6 * star.phase),
      );
    }
    final center = Offset(size.width * 0.84, size.height * 0.26);
    canvas
      ..drawCircle(center, 50, _blurred(const Color(0x59C9D6F5), 26))
      ..drawCircle(center, 22, Paint()..color = const Color(0xFFF1F3FA));
  }

  @override
  bool shouldRepaint(_PanoramaPainter old) => old.weather != weather;
}
