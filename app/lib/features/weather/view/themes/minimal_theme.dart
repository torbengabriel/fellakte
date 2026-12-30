import 'package:flutter/widgets.dart';

import '../../../../core/app_theme.dart';
import 'weather_icon.dart';
import 'weather_parts.dart';

/// Lots of space, with soft hills in the background.
class MinimalTheme extends StatelessWidget {
  const MinimalTheme(this.content, {super.key});

  final WeatherContent content;

  @override
  Widget build(BuildContext context) => WeatherFrame(
    foreground: AppColors.text,
    background: const CustomPaint(painter: _HillsPainter()),
    child: Row(
      children: [
        Expanded(
          flex: 4,
          child: WeatherSummary(content, pinColor: AppColors.primary),
        ),
        Container(width: 1, height: 130, color: const Color(0xFFD9DCE0)),
        Expanded(
          flex: 5,
          child: Center(
            child: WeatherIcon(
              content.weather.condition,
              isDay: content.weather.isDay,
              size: 96,
              color: AppColors.text,
            ),
          ),
        ),
      ],
    ),
  );
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.surface);

    void fill(Path path, List<Color> colors) => canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(path.getBounds()),
    );

    // A cloud, far away.
    fill(
      Path()
        ..moveTo(w * 0.48, h * 0.5)
        ..quadraticBezierTo(w * 0.55, h * 0.36, w * 0.63, h * 0.42)
        ..cubicTo(w * 0.7, h * 0.05, w * 0.92, h * 0.02, w, h * 0.22)
        ..lineTo(w, h * 0.75)
        ..lineTo(w * 0.48, h * 0.75)
        ..close(),
      const [Color(0xFFE9EBEF), Color(0x00F6F7F8)],
    );
    fill(
      Path()
        ..moveTo(w * 0.58, h)
        ..cubicTo(w * 0.72, h * 0.95, w * 0.78, h * 0.52, w, h * 0.46)
        ..lineTo(w, h)
        ..close(),
      const [Color(0xFFFBE0E0), Color(0xFFF9D3D3)],
    );
    fill(
      Path()
        ..moveTo(w * 0.4, h)
        ..cubicTo(w * 0.58, h * 0.62, w * 0.72, h * 0.72, w * 0.84, h * 0.82)
        ..cubicTo(w * 0.92, h * 0.88, w * 0.96, h * 0.82, w, h * 0.78)
        ..lineTo(w, h)
        ..close(),
      const [Color(0xFFF08C8A), Color(0xFFF9C9C8)],
    );
  }

  @override
  bool shouldRepaint(_HillsPainter old) => false;
}
