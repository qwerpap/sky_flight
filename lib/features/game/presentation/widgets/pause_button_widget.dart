import 'package:flutter/material.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/theme/app_colors.dart';

class PauseButtonWidget extends StatelessWidget {
  final bool isPaused;
  final VoidCallback onPressed;

  const PauseButtonWidget({
    super.key,
    required this.isPaused,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: GameConstants.pauseButtonTopPadding,
      right: GameConstants.pauseButtonRightPadding,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          isPaused ? Icons.play_arrow : Icons.pause,
          color: AppColors.whiteColor,
          size: GameConstants.pauseButtonIconSize,
        ),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.pauseButtonBackground.withOpacity(AppColors.opacity03),
          padding: const EdgeInsets.all(GameConstants.pauseButtonPadding),
          shape: const CircleBorder(),
        ),
      ),
    );
  }
}

