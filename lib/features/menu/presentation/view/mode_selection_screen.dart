import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/services/progress_service.dart';
import '../../../../core/services/user_service.dart';
import '../../../game/domain/models/game_mode.dart';
import '../../../game/domain/models/game_settings.dart';
import '../../../game/presentation/cubit/game_cubit.dart';
import '../../../../core/constants/menu_constants.dart';

class ModeSelectionScreen extends StatefulWidget {
  const ModeSelectionScreen({super.key});

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  Map<GameMode, int> _bestScores = {};

  @override
  void initState() {
    super.initState();
    _loadBestScores();
  }

  Future<void> _loadBestScores() async {
    final classicBest = await ProgressService.getBestScore(GameMode.classic);
    final challengeBest = await ProgressService.getBestScore(GameMode.challenge);

    setState(() {
      if (classicBest > 0) {
        _bestScores[GameMode.classic] = classicBest;
      }
      if (challengeBest > 0) {
        _bestScores[GameMode.challenge] = challengeBest;
      }
    });
  }

  Future<void> _handleModeSelected(GameMode mode, BuildContext context) async {
    // Check if user exists before starting game
    final hasUser = await UserService.hasUser();
    if (!hasUser) {
      if (mounted) {
        context.go(NavigationConstants.onboarding);
      }
      return;
    }

    if (mode == GameMode.classic) {
      final cubit = context.read<GameCubit>();
      final settings = GameSettings(mode: GameMode.classic);
      cubit.setGameSettings(settings);
      if (mounted) {
        context.go(NavigationConstants.game);
      }
    } else if (mode == GameMode.levels) {
      if (mounted) {
        context.go(NavigationConstants.levelSelection);
      }
    } else if (mode == GameMode.challenge) {
      final cubit = context.read<GameCubit>();
      final settings = GameSettings(
        mode: GameMode.challenge,
        timeLimit: 60, // 60 seconds for challenge
      );
      cubit.setGameSettings(settings);
      if (mounted) {
        context.go(NavigationConstants.game);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              AppColors.skyBlueDark,
              AppColors.skyBlueMedium,
              AppColors.skyBlueLight,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.whiteColor,
                        size: 28,
                      ),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(NavigationConstants.menu);
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Select Mode',
                      style: AppFonts.headlineLarge.copyWith(
                        color: AppColors.whiteColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MenuConstants.horizontalPadding,
                  ),
                  child: ListView(
                    children: [
                      const SizedBox(height: 20),
                      _buildModeCard(
                        mode: GameMode.classic,
                        icon: Icons.all_inclusive_rounded,
                      ),
                      const SizedBox(height: 16),
                      _buildModeCard(
                        mode: GameMode.levels,
                        icon: Icons.stairs_rounded,
                      ),
                      const SizedBox(height: 16),
                      _buildModeCard(
                        mode: GameMode.challenge,
                        icon: Icons.timer_rounded,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeCard({
    required GameMode mode,
    required IconData icon,
  }) {
    final bestScore = _bestScores[mode];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor.withOpacity(0.3),
            AppColors.primaryColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(MenuConstants.buttonBorderRadius),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleModeSelected(mode, context),
          borderRadius: BorderRadius.circular(MenuConstants.buttonBorderRadius),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        mode.displayName,
                        style: AppFonts.headlineMedium.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        mode.description,
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.greyColor,
                          fontSize: 14,
                        ),
                      ),
                      if (bestScore != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Best: $bestScore seconds',
                          style: AppFonts.bodyMedium.copyWith(
                            color: AppColors.primaryColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
