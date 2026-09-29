import 'package:flutter/material.dart';

class ToothIconWidget extends StatelessWidget {
  final double size;
  final Color color;

  const ToothIconWidget({
    super.key,
    this.size = 28,
    this.color = const Color(0xFFEF4444),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ToothPainter(color: color),
    );
  }
}

class _ToothPainter extends CustomPainter {
  final Color color;

  _ToothPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final w = size.width;
    final h = size.height;

    // Top crown left bump
    path.moveTo(w * 0.3, h * 0.15);
    path.cubicTo(w * 0.1, h * 0.15, w * 0.1, h * 0.5, w * 0.25, h * 0.7);
    // Left root
    path.cubicTo(w * 0.3, h * 0.85, w * 0.35, h * 0.9, w * 0.38, h * 0.85);
    path.cubicTo(w * 0.42, h * 0.7, w * 0.45, h * 0.5, w * 0.5, h * 0.5);
    // Right root
    path.cubicTo(w * 0.55, h * 0.5, w * 0.58, h * 0.7, w * 0.62, h * 0.85);
    path.cubicTo(w * 0.65, h * 0.9, w * 0.7, h * 0.85, w * 0.75, h * 0.7);
    // Top crown right bump
    path.cubicTo(w * 0.9, h * 0.5, w * 0.9, h * 0.15, w * 0.7, h * 0.15);
    // Indentation top middle
    path.cubicTo(w * 0.6, h * 0.18, w * 0.4, h * 0.18, w * 0.3, h * 0.15);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EyeIconWidget extends StatelessWidget {
  final double size;
  final Color color;

  const EyeIconWidget({
    super.key,
    this.size = 28,
    this.color = const Color(0xFF0284C7),
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.remove_red_eye_outlined,
      size: size,
      color: color,
    );
  }
}

class LungsIconWidget extends StatelessWidget {
  final double size;
  final Color color;

  const LungsIconWidget({
    super.key,
    this.size = 28,
    this.color = const Color(0xFFDC2626),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _LungsPainter(color: color),
    );
  }
}

class _LungsPainter extends CustomPainter {
  final Color color;

  _LungsPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Trachea
    final trachea = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.5, h * 0.4)
      ..moveTo(w * 0.5, h * 0.35)
      ..lineTo(w * 0.32, h * 0.45)
      ..moveTo(w * 0.5, h * 0.35)
      ..lineTo(w * 0.68, h * 0.45);
    canvas.drawPath(trachea, paint);

    // Left Lung
    final leftLung = Path()
      ..moveTo(w * 0.32, h * 0.45)
      ..cubicTo(w * 0.1, h * 0.45, w * 0.05, h * 0.7, w * 0.25, h * 0.9)
      ..cubicTo(w * 0.42, h * 0.95, w * 0.45, h * 0.6, w * 0.32, h * 0.45);
    canvas.drawPath(leftLung, paint);

    // Right Lung
    final rightLung = Path()
      ..moveTo(w * 0.68, h * 0.45)
      ..cubicTo(w * 0.9, h * 0.45, w * 0.95, h * 0.7, w * 0.75, h * 0.9)
      ..cubicTo(w * 0.58, h * 0.95, w * 0.55, h * 0.6, w * 0.68, h * 0.45);
    canvas.drawPath(rightLung, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EarIconWidget extends StatelessWidget {
  final double size;
  final Color color;

  const EarIconWidget({
    super.key,
    this.size = 28,
    this.color = const Color(0xFFD97706),
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.hearing_outlined,
      size: size,
      color: color,
    );
  }
}

Widget buildServiceIcon(String iconType, {double size = 28}) {
  switch (iconType) {
    case 'tooth':
      return ToothIconWidget(size: size, color: const Color(0xFFEF4444));
    case 'eye':
      return EyeIconWidget(size: size, color: const Color(0xFF0284C7));
    case 'lungs':
      return LungsIconWidget(size: size, color: const Color(0xFFDC2626));
    case 'ear':
      return EarIconWidget(size: size, color: const Color(0xFFD97706));
    default:
      return Icon(Icons.medical_services_outlined, size: size, color: const Color(0xFF129AA6));
  }
}
