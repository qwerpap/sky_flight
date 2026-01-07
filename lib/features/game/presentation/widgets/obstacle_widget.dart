import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/obstacle.dart';

/// Widget that renders a pair of obstacles (top and bottom) with a vertical gap
class ObstacleWidget extends StatelessWidget {
  final Obstacle obstacle;
  final double screenWidth;
  final double screenHeight;

  const ObstacleWidget({
    super.key,
    required this.obstacle,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    final obstacleScreenX = obstacle.x * screenWidth;
    final obstacleWidth = obstacle.width * screenWidth;

    return Stack(
      children: [
        // Top obstacle (from top of screen to gap top)
        if (obstacle.topObstacleBottomY > 0)
          Positioned(
            left: obstacleScreenX,
            top: 0,
            width: obstacleWidth,
            height: obstacle.topObstacleBottomY * screenHeight,
            child: CustomPaint(
              painter: _ObstaclePainter(isTop: true),
            ),
          ),
        // Bottom obstacle (from gap bottom to bottom of screen)
        if (obstacle.bottomObstacleTopY < 1.0)
          Positioned(
            left: obstacleScreenX,
            top: obstacle.bottomObstacleTopY * screenHeight,
            width: obstacleWidth,
            height: (1.0 - obstacle.bottomObstacleTopY) * screenHeight,
            child: CustomPaint(
              painter: _ObstaclePainter(isTop: false),
            ),
          ),
      ],
    );
  }
}

class _ObstaclePainter extends CustomPainter {
  final bool isTop;

  _ObstaclePainter({required this.isTop});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.mountainBrown
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = AppColors.mountainBrownDark
      ..style = PaintingStyle.fill;

    // Draw rectangular obstacle
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(rect, paint);

    // Add texture lines
    final linePaint = Paint()
      ..color = AppColors.mountainBrownDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw vertical lines for texture
    for (int i = 0; i < 5; i++) {
      final x = size.width * (i + 1) / 6;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        linePaint,
      );
    }

    // Add rounded top/bottom edge
    if (isTop) {
      // Rounded bottom edge
      final path = Path()
        ..moveTo(0, size.height)
        ..quadraticBezierTo(
          size.width / 2,
          size.height - 10,
          size.width,
          size.height,
        )
        ..lineTo(size.width, 0)
        ..lineTo(0, 0)
        ..close();
      canvas.drawPath(path, darkPaint);
    } else {
      // Rounded top edge
      final path = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(
          size.width / 2,
          10,
          size.width,
          0,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, darkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
