import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.tertiary,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: AppColors.lightGreen.withValues(alpha: 0.7)),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: const CustomPaint(
        painter: _TopographicLeafPainter(),
        child: SizedBox.expand(),
      ),
    );
  }
}

class _TopographicLeafPainter extends CustomPainter {
  const _TopographicLeafPainter();

  /// Logical 240x240 design space the contour paths are defined in.
  static const double _designSize = 240;
  static const double _strokeWidth = 9;

  /// Parsed once for the lifetime of the isolate instead of on every paint.
  static final List<({Path path, Color color})> _contours = [
    (
      path: _pathFor('M48 192 C48 96 96 48 192 44 C188 140 140 192 48 192 Z'),
      color: AppColors.primary,
    ),
    (
      path: _pathFor('M72 184 C72 110 110 72 184 68 C180 142 142 184 72 184 Z'),
      color: AppColors.secondary,
    ),
    (
      path: _pathFor('M96 176 C96 124 124 96 176 92 C172 144 144 176 96 176 Z'),
      color: AppColors.middleGreen,
    ),
    (
      path: _pathFor(
        'M118 166 C118 136 136 118 166 114 C162 144 144 166 118 166 Z',
      ),
      color: AppColors.lightGreen,
    ),
  ];

  static final RegExp _numberPattern = RegExp(r'-?\d+(?:\.\d+)?');

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / _designSize, size.height / _designSize);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final contour in _contours) {
      canvas.drawPath(contour.path, paint..color = contour.color);
    }
    canvas.restore();
  }

  static Path _pathFor(String commands) {
    final values = _numberPattern
        .allMatches(commands)
        .map((match) => double.parse(match.group(0)!))
        .toList();
    final path = Path()..moveTo(values[0], values[1]);
    var index = 2;
    while (index + 5 < values.length) {
      path.cubicTo(
        values[index],
        values[index + 1],
        values[index + 2],
        values[index + 3],
        values[index + 4],
        values[index + 5],
      );
      index += 6;
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _TopographicLeafPainter oldDelegate) => false;
}
