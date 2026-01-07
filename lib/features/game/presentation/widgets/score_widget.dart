import 'package:flutter/material.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/theme/app_colors.dart';

class ScoreWidget extends StatelessWidget {
  final int score;

  const ScoreWidget({
    super.key,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: GameConstants.scoreTopPadding,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: GameConstants.scoreHorizontalPadding,
            vertical: GameConstants.scoreVerticalPadding,
          ),
          decoration: BoxDecoration(
            color: AppColors.scoreBackground.withOpacity(AppColors.opacity03),
            borderRadius: BorderRadius.circular(GameConstants.scoreBorderRadius),
          ),
          child: Text(
            'Time: ${score}s',
            style: const TextStyle(
              fontSize: GameConstants.scoreFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.whiteColor,
            ),
          ),
        ),
      ),
    );
  }
}

