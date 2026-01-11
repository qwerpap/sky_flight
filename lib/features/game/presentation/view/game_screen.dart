import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/services/progress_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/services/user_service.dart';
import '../../domain/models/obstacle.dart';
import '../../domain/models/game_mode.dart';
import '../../domain/models/game_settings.dart';
import '../../data/repositories/level_repository.dart';
import '../../../profile/presentation/cubit/user_cubit.dart';
import '../../../profile/presentation/cubit/user_state.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import '../widgets/airplane_widget.dart';
import '../widgets/obstacle_widget.dart';
import '../widgets/score_widget.dart';
import '../widgets/pause_button_widget.dart';
import '../widgets/restart_button_widget.dart';
import '../widgets/pause_dialog_widget.dart';
import '../widgets/game_over_dialog_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  Ticker? _ticker;
  GameCubit? _gameCubit;
  bool _isGameOverDialogShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _gameCubit ??= context.read<GameCubit>();
  }

  @override
  void initState() {
    super.initState();
    _isGameOverDialogShown = false;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Check if user exists before starting game
      final hasUser = await UserService.hasUser();
      if (!hasUser || !mounted) {
        if (mounted) {
          context.go(NavigationConstants.onboarding);
        }
        return;
      }

      // Update last played at
      context.read<UserCubit>().updateLastPlayedAt();

      final cubit = _gameCubit;
      if (cubit != null) {
        // Set default classic mode if no settings
        if (cubit.state.settings == null) {
          final defaultSettings = GameSettings(mode: GameMode.classic);
          cubit.setGameSettings(defaultSettings);
        }
        cubit.startGame();
        _startGameUpdate();
      }
    });
  }

  void _startGameUpdate() {
    _ticker?.dispose();
    _ticker = createTicker((_) {
      if (!mounted || _gameCubit == null) return;
      final screenSize = MediaQuery.of(context).size;
      _gameCubit!.updateGame(screenSize.width, screenSize.height);
    });
    _ticker?.start();
  }

  void _stopGameUpdate() {
    _ticker?.stop();
  }

  @override
  void dispose() {
    LoggerService.debug('GameScreen: Disposing, resetting dialog flag');
    _isGameOverDialogShown = false;
    _ticker?.dispose();
    _gameCubit?.stopGame();
    super.dispose();
  }

  void _handlePauseButton() {
    final cubit = _gameCubit;
    if (cubit == null) return;
    final state = cubit.state;

    if (state.isPaused) {
      cubit.resumeGame();
      _startGameUpdate();
      return;
    }

    cubit.pauseGame();
    _stopGameUpdate();
    _showPauseDialog();
  }

  void _showPauseDialog() {
    final cubit = _gameCubit;
    if (cubit == null) return;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => WillPopScope(
        onWillPop: () async {
          cubit.resumeGame();
          _startGameUpdate();
          return true;
        },
        child: PauseDialogWidget(
          onContinue: () {
            cubit.resumeGame();
            _startGameUpdate();
          },
          onMenu: () {
            Navigator.of(dialogContext, rootNavigator: true).pop();
            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                cubit.stopGame();
                context.go(NavigationConstants.menu);
              }
            });
          },
        ),
      ),
    );
  }

  void _handleRestart() {
    LoggerService.debug('GameScreen: Restarting game, resetting dialog flag');
    _isGameOverDialogShown = false;
    _gameCubit?.restartGame();
    _startGameUpdate();
  }

  Future<void> _showGameOverDialog() async {
    if (!mounted) return;
    
    // Protect against duplicate dialog showing
    if (_isGameOverDialogShown) {
      LoggerService.debug('GameScreen: Dialog already shown, skipping');
      return;
    }

    final cubit = _gameCubit;
    if (cubit == null) return;
    final state = cubit.state;

    LoggerService.debug('GameScreen: Attempt to show Game Over dialog');
    _isGameOverDialogShown = true;

    int? bestScore;
    if (state.settings != null && state.currentLevel != null) {
      bestScore = await ProgressService.getBestScore(
        state.settings!.mode,
        levelId: state.currentLevel!.id,
      );
    } else if (state.settings != null &&
        state.settings!.mode == GameMode.classic) {
      bestScore = await ProgressService.getBestScore(GameMode.classic);
    }

    if (!mounted) {
      LoggerService.debug('GameScreen: Widget not mounted after async, resetting flag');
      _isGameOverDialogShown = false;
      return;
    }

    LoggerService.debug('GameScreen: Showing Game Over dialog');
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameOverDialogWidget(
        score: state.score,
        bestScore: bestScore,
        isLevelCompleted: state.isLevelCompleted,
        mode: state.settings?.mode,
        currentLevelId: state.currentLevel?.id,
        onRestart: () {
          if (mounted) _handleRestart();
        },
        onMenu: () {
          LoggerService.debug('GameScreen: onMenu callback called');
          if (!mounted) {
            LoggerService.debug('GameScreen: Widget not mounted, skipping navigation');
            return;
          }
          // Keep flag set to prevent BlocListener from showing dialog again
          // Flag will be reset when widget is disposed or game restarts
          LoggerService.debug('GameScreen: Keeping dialog flag set to prevent re-show');
          // Stop game first (this may trigger listener, but flag is still set)
          LoggerService.debug('GameScreen: Stopping game');
          cubit.stopGame();
          // Navigate immediately after stopping game
          LoggerService.debug('GameScreen: Navigating to menu');
          context.go(NavigationConstants.menu);
        },
        onNextLevel: state.isLevelCompleted &&
                state.currentLevel != null &&
                state.settings?.mode == GameMode.levels
            ? () {
                if (!mounted) return;
                LoggerService.debug('GameScreen: Resetting dialog flag for next level');
                _isGameOverDialogShown = false;
                final nextLevelId = state.currentLevel!.id + 1;
                final nextLevel =
                    LevelRepository.getLevelById(nextLevelId);
                if (nextLevel != null) {
                  final settings = GameSettings(
                    mode: GameMode.levels,
                    level: nextLevel,
                  );
                  cubit.setGameSettings(settings);
                  cubit.startGame();
                  _startGameUpdate();
                }
              }
            : null,
      ),
    );
  }

  List<Widget> _buildObstacles(
    List<Obstacle> obstacles,
    double screenWidth,
    double screenHeight,
  ) {
    return obstacles
        .map(
          (obstacle) => ObstacleWidget(
            obstacle: obstacle,
            screenWidth: screenWidth,
            screenHeight: screenHeight,
          ),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: BlocListener<GameCubit, GameState>(
        listener: (context, state) {
          if (!state.isGameOver) {
            // Reset flag when game is not over (e.g., after restart)
            if (_isGameOverDialogShown) {
              LoggerService.debug('GameScreen: Game not over, resetting dialog flag');
              _isGameOverDialogShown = false;
            }
            return;
          }
          // Only show dialog if flag is not set
          if (_isGameOverDialogShown) {
            LoggerService.debug('GameScreen: Dialog flag set, skipping show in listener');
            return;
          }
          _stopGameUpdate();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_isGameOverDialogShown) {
              _showGameOverDialog();
            } else {
              LoggerService.debug('GameScreen: Dialog already shown, skipping in postFrameCallback');
            }
          });
        },
        child: BlocBuilder<GameCubit, GameState>(
          builder: (context, state) {
            return GestureDetector(
              onTap: () => _gameCubit?.onTap(),
              child: Container(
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
                  child: Stack(
                    children: [
                      AirplaneWidget(
                        airplaneY: state.airplaneY,
                        screenWidth: screenSize.width,
                        screenHeight: screenSize.height,
                      ),
                      ..._buildObstacles(
                        state.obstacles,
                        screenSize.width,
                        screenSize.height,
                      ),
                      ScoreWidget(score: state.score),
                      // User nickname in top left corner
                      Positioned(
                        top: 10,
                        left: 10,
                        child: BlocBuilder<UserCubit, UserState>(
                          builder: (context, userState) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.dialogBackgroundDark
                                    .withOpacity(0.7),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.primaryColor.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primaryColor,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    userState.displayName,
                                    style: const TextStyle(
                                      color: AppColors.whiteColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      if (!state.isGameOver) ...[
                        PauseButtonWidget(
                          isPaused: state.isPaused,
                          onPressed: _handlePauseButton,
                        ),
                        RestartButtonWidget(onPressed: _handleRestart),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
