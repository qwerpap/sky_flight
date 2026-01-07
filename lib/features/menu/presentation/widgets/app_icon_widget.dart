import 'package:flutter/material.dart';
import '../../../../core/constants/menu_constants.dart';
import '../../../../core/theme/app_colors.dart';

class _AirplanePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.airplaneBody
      ..style = PaintingStyle.fill;

    final windowPaint = Paint()
      ..color = AppColors.airplaneWindow
      ..style = PaintingStyle.fill;

    final wingPaint = Paint()
      ..color = AppColors.airplaneWing
      ..style = PaintingStyle.fill;

    // Airplane body (fuselage)
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.2, size.height * 0.3, size.width * 0.6, size.height * 0.4),
      const Radius.circular(8),
    );
    canvas.drawRRect(bodyRect, paint);

    // Airplane nose
    final nosePath = Path()
      ..moveTo(size.width * 0.2, size.height * 0.5)
      ..lineTo(0, size.height * 0.5)
      ..lineTo(size.width * 0.1, size.height * 0.4)
      ..close();
    canvas.drawPath(nosePath, paint);

    // Airplane tail
    final tailPath = Path()
      ..moveTo(size.width * 0.8, size.height * 0.5)
      ..lineTo(size.width, size.height * 0.5)
      ..lineTo(size.width * 0.9, size.height * 0.35)
      ..close();
    canvas.drawPath(tailPath, paint);

    // Wings
    final wingRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.3, size.height * 0.5, size.width * 0.4, size.height * 0.15),
      const Radius.circular(4),
    );
    canvas.drawRRect(wingRect, wingPaint);

    // Window
    canvas.drawCircle(
      Offset(size.width * 0.4, size.height * 0.5),
      size.width * 0.08,
      windowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppIconWidget extends StatelessWidget {
  const AppIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MenuConstants.appIconSize,
      height: MenuConstants.appIconSize,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          MenuConstants.appIconBorderRadius,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColor,
            AppColors.secondaryGradientBlue,
          ],
        ),
      ),
      child: Center(
        child: CustomPaint(
          size: Size(
            MenuConstants.airplaneIconWidth,
            MenuConstants.airplaneIconHeight,
          ),
          painter: _AirplanePainter(),
        ),
      ),
    );
  }
}

