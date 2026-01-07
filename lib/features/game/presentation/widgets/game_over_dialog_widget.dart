import 'package:flutter/material.dart';
import '../../../../core/shared/widgets/base_dialog_widget.dart';
import '../../../../core/shared/widgets/dialog_button_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';

class GameOverDialogWidget extends StatelessWidget {
  final int score;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  const GameOverDialogWidget({
    super.key,
    required this.score,
    required this.onRestart,
    required this.onMenu,
  });

  void _handleMenu(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) => onMenu());
  }

  void _handleRestart(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) => onRestart());
  }

  @override
  Widget build(BuildContext context) {
    return BaseDialogWidget(
      title: 'Game Over',
      content: Text(
        'Your score: $score seconds',
        style: AppFonts.bodyLarge.copyWith(
          fontSize: 18,
          color: AppColors.greyColor,
        ),
        textAlign: TextAlign.center,
      ),
      primaryButton: DialogButtonBuilder.buildPrimaryButton(
        text: 'Restart',
        icon: Icons.refresh_rounded,
        onTap: () => _handleRestart(context),
      ),
      secondaryButton: DialogButtonBuilder.buildSecondaryButton(
        text: 'Menu',
        icon: Icons.home_rounded,
        onTap: () => _handleMenu(context),
      ),
    );
  }
}
