import 'package:flutter/material.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/constants/image_source.dart';

class AirplaneWidget extends StatelessWidget {
  final double airplaneY;
  final double screenWidth;
  final double screenHeight;

  const AirplaneWidget({
    super.key,
    required this.airplaneY,
    required this.screenWidth,
    required this.screenHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: GameConstants.airplaneX * screenWidth - GameConstants.airplaneWidth / 2,
      top: airplaneY * screenHeight - GameConstants.airplaneHeight / 2,
      child: Image.asset(
        ImageSource.plane,
        width: GameConstants.airplaneWidth,
        height: GameConstants.airplaneHeight,
        fit: BoxFit.contain,
      ),
    );
  }
}

