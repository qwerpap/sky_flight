import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/obstacle.dart';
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _gameCubit ??= context.read<GameCubit>();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _gameCubit?.startGame();
      _startGameUpdate();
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
    _gameCubit?.restartGame();
    _startGameUpdate();
  }

  void _showGameOverDialog() {
    if (!mounted) return;
    final cubit = _gameCubit;
    if (cubit == null) return;
    final state = cubit.state;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => GameOverDialogWidget(
        score: state.score,
        onRestart: () {
          if (mounted) _handleRestart();
        },
        onMenu: () {
          if (mounted) {
            cubit.stopGame();
            context.go(NavigationConstants.menu);
          }
        },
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
          if (!state.isGameOver) return;
          _stopGameUpdate();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showGameOverDialog();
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
