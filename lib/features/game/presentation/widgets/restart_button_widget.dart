import 'package:flutter/material.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/theme/app_colors.dart';

class RestartButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;

  const RestartButtonWidget({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: GameConstants.pauseButtonTopPadding +
          GameConstants.pauseButtonIconSize +
          GameConstants.pauseButtonPadding * 2 +
          8, // Add spacing
      right: GameConstants.restartButtonRightPadding,
      child: IconButton(
        onPressed: onPressed,
        icon: const Icon(
          Icons.refresh,
          color: AppColors.whiteColor,
          size: GameConstants.restartButtonIconSize,
        ),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.restartButtonBackground.withOpacity(
            AppColors.opacity03,
          ),
          padding: const EdgeInsets.all(GameConstants.restartButtonPadding),
          shape: const CircleBorder(),
        ),
      ),
    );
  }
}

