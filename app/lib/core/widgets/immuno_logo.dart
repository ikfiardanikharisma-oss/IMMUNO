import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// CustomPainter logo Immuno (2 lingkaran tumpang tindih di kanvas 64x64).
class ImmunoLogoPainter extends CustomPainter {
  const ImmunoLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 64;
    canvas.drawCircle(
      Offset(23 * s, 32 * s),
      17 * s,
      Paint()..color = AppColors.primary,
    );
    canvas.drawCircle(
      Offset(41 * s, 32 * s),
      17 * s,
      Paint()..color = AppColors.accent.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Widget logo Immuno; ukuran standar 30 (header) dan 104 (splash).
class ImmunoLogo extends StatelessWidget {
  const ImmunoLogo({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: ImmunoLogoPainter()),
    );
  }
}
