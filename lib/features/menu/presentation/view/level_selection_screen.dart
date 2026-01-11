import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/services/progress_service.dart';
import '../../../../core/services/user_service.dart';
import '../../../game/domain/models/level.dart';
import '../../../game/data/repositories/level_repository.dart';
import '../../../game/domain/models/game_settings.dart';
import '../../../game/domain/models/game_mode.dart';
import '../../../game/presentation/cubit/game_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/menu_constants.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  List<Level> _levels = [];
  Set<int> _completedLevels = {};
  Map<int, int> _bestScores = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final levels = LevelRepository.getAllLevels();
    final completed = await ProgressService.getCompletedLevels();

    final bestScores = <int, int>{};
    for (final level in levels) {
      final best = await ProgressService.getBestScore(
        GameMode.levels,
        levelId: level.id,
      );
      if (best > 0) {
        bestScores[level.id] = best;
      }
    }

    setState(() {
      _levels = levels;
      _completedLevels = completed;
      _bestScores = bestScores;
    });
  }

  Future<void> _handleLevelSelected(Level level) async {
    // Check if user exists before starting game
    final hasUser = await UserService.hasUser();
    if (!hasUser) {
      if (mounted) {
        context.go(NavigationConstants.onboarding);
      }
      return;
    }

    final isUnlocked = await ProgressService.isLevelUnlocked(level.id);
    if (!isUnlocked) return;

    final cubit = context.read<GameCubit>();
    final settings = GameSettings(
      mode: GameMode.levels,
      level: level,
    );
    cubit.setGameSettings(settings);

    if (mounted) {
      context.go(NavigationConstants.game);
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
                      'Select Level',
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
                child: GridView.builder(
                  padding: const EdgeInsets.all(MenuConstants.horizontalPadding),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _levels.length,
                  itemBuilder: (context, index) {
                    final level = _levels[index];
                    final isUnlocked = index == 0 ||
                        _completedLevels.contains(_levels[index - 1].id);
                    final isCompleted = _completedLevels.contains(level.id);
                    final bestScore = _bestScores[level.id];

                    return _buildLevelCard(
                      level: level,
                      isUnlocked: isUnlocked,
                      isCompleted: isCompleted,
                      bestScore: bestScore,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelCard({
    required Level level,
    required bool isUnlocked,
    required bool isCompleted,
    int? bestScore,
  }) {
    return Opacity(
      opacity: isUnlocked ? 1.0 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          gradient: isUnlocked
              ? LinearGradient(
                  colors: isCompleted
                      ? [
                          AppColors.primaryColor.withOpacity(0.4),
                          AppColors.primaryColor.withOpacity(0.2),
                        ]
                      : [
                          AppColors.primaryColor.withOpacity(0.3),
                          AppColors.primaryColor.withOpacity(0.1),
                        ],
                )
              : null,
          color: isUnlocked ? null : AppColors.greyColor.withOpacity(0.2),
          borderRadius: BorderRadius.circular(MenuConstants.buttonBorderRadius),
          border: Border.all(
            color: isUnlocked
                ? (isCompleted
                    ? AppColors.primaryColor
                    : AppColors.primaryColor.withOpacity(0.5))
                : AppColors.greyColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isUnlocked
                ? () => _handleLevelSelected(level)
                : null,
            borderRadius: BorderRadius.circular(MenuConstants.buttonBorderRadius),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!isUnlocked)
                    const Icon(
                      Icons.lock_rounded,
                      color: AppColors.greyColor,
                      size: 32,
                    )
                  else if (isCompleted)
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: AppColors.whiteColor,
                        size: 28,
                      ),
                    )
                  else
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryColor,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${level.id}',
                          style: AppFonts.headlineMedium.copyWith(
                            color: AppColors.primaryColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    level.name,
                    style: AppFonts.headlineMedium.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Target: ${level.targetScore}',
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.greyColor,
                      fontSize: 12,
                    ),
                  ),
                  if (bestScore != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Best: $bestScore',
                      style: AppFonts.bodyMedium.copyWith(
                        color: AppColors.primaryColor,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
