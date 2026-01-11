import 'package:flutter/material.dart';
import '../../../../core/shared/widgets/base_dialog_widget.dart';
import '../../../../core/shared/widgets/dialog_button_builder.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/models/game_mode.dart';
import '../../../../core/services/progress_service.dart';
import '../../data/repositories/level_repository.dart';

class GameOverDialogWidget extends StatefulWidget {
  final int score;
  final int? bestScore;
  final bool isLevelCompleted;
  final GameMode? mode;
  final int? currentLevelId;
  final VoidCallback onRestart;
  final VoidCallback onMenu;
  final VoidCallback? onNextLevel;

  const GameOverDialogWidget({
    super.key,
    required this.score,
    this.bestScore,
    this.isLevelCompleted = false,
    this.mode,
    this.currentLevelId,
    required this.onRestart,
    required this.onMenu,
    this.onNextLevel,
  });

  @override
  State<GameOverDialogWidget> createState() => _GameOverDialogWidgetState();
}

class _GameOverDialogWidgetState extends State<GameOverDialogWidget> {
  bool _nextLevelAvailable = false;

  @override
  void initState() {
    super.initState();
    LoggerService.debug('GameOverDialogWidget: opened');
    _checkNextLevelAvailability();
  }

  Future<void> _checkNextLevelAvailability() async {
    if (widget.currentLevelId == null) {
      return;
    }

    final nextLevelId = widget.currentLevelId! + 1;
    final isUnlocked = await ProgressService.isLevelUnlocked(nextLevelId);
    final nextLevel = LevelRepository.getLevelById(nextLevelId);

    setState(() {
      _nextLevelAvailable = isUnlocked && nextLevel != null;
    });
  }

  Future<void> _handleMenu(BuildContext context) async {
    LoggerService.debug('GameOverDialogWidget: Menu button pressed');
    // Close dialog first
    Navigator.of(context, rootNavigator: true).pop();
    LoggerService.debug('GameOverDialogWidget: Dialog pop called');
    // Execute callback immediately after pop to prevent listener from showing dialog again
    LoggerService.debug('GameOverDialogWidget: Executing onMenu callback');
    widget.onMenu();
  }

  Future<void> _handleRestart(BuildContext context) async {
    LoggerService.debug('GameOverDialogWidget: Restart button pressed');
    // Close dialog first
    Navigator.of(context, rootNavigator: true).pop();
    LoggerService.debug('GameOverDialogWidget: Dialog pop called');
    // Wait for dialog animation to complete (2 frames)
    await Future.delayed(const Duration(milliseconds: 150));
    LoggerService.debug('GameOverDialogWidget: Executing onRestart callback');
    widget.onRestart();
  }

  Future<void> _handleNextLevel(BuildContext context) async {
    if (widget.onNextLevel == null) return;
    LoggerService.debug('GameOverDialogWidget: Next Level button pressed');
    // Close dialog first
    Navigator.of(context, rootNavigator: true).pop();
    LoggerService.debug('GameOverDialogWidget: Dialog pop called');
    // Wait for dialog animation to complete (2 frames)
    await Future.delayed(const Duration(milliseconds: 150));
    LoggerService.debug('GameOverDialogWidget: Executing onNextLevel callback');
    widget.onNextLevel!();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isLevelCompleted ? 'Level Completed!' : 'Game Over';
    final bestScoreText = widget.bestScore != null
        ? 'Best: ${widget.bestScore} seconds'
        : null;

    return BaseDialogWidget(
      title: title,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Your score: ${widget.score} seconds',
            style: AppFonts.bodyLarge.copyWith(
              fontSize: 18,
              color: AppColors.greyColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (bestScoreText != null) ...[
            const SizedBox(height: 8),
            Text(
              bestScoreText,
              style: AppFonts.bodyMedium.copyWith(
                fontSize: 16,
                color: AppColors.primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
      primaryButton: DialogButtonBuilder.buildPrimaryButton(
        text: widget.isLevelCompleted && _nextLevelAvailable
            ? 'Next Level'
            : 'Restart',
        icon: widget.isLevelCompleted && _nextLevelAvailable
            ? Icons.arrow_forward_rounded
            : Icons.refresh_rounded,
        onTap: () {
          if (widget.isLevelCompleted && _nextLevelAvailable) {
            _handleNextLevel(context);
          } else {
            _handleRestart(context);
          }
        },
      ),
      secondaryButton: Row(
        children: [
          if (!widget.isLevelCompleted || !_nextLevelAvailable)
            Expanded(
              child: DialogButtonBuilder.buildSecondaryButton(
                text: 'Restart',
                icon: Icons.refresh_rounded,
                onTap: () => _handleRestart(context),
              ),
            ),
          if (!widget.isLevelCompleted || !_nextLevelAvailable)
            const SizedBox(width: 12),
          Expanded(
            child: DialogButtonBuilder.buildSecondaryButton(
              text: 'Menu',
              icon: Icons.home_rounded,
              onTap: () => _handleMenu(context),
            ),
          ),
        ],
      ),
    );
  }
}
