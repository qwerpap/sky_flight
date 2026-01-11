import 'dart:math';
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/services/leaderboard_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../../../core/services/progress_service.dart';
import '../../domain/models/obstacle.dart';
import '../../domain/models/game_settings.dart';
import '../../domain/models/game_mode.dart';
import '../../domain/models/obstacle_type.dart';
import 'game_state.dart';

class GameCubit extends Cubit<GameState> {
  GameCubit() : super(const GameState()) {
    LoggerService.info('GameCubit initialized');
  }

  DateTime? _lastUpdateTime;
  DateTime? _lastObstacleSpawnTime;
  DateTime? _gameStartTime;
  bool _scoreSaved = false;
  int _obstacleIdCounter = 0;
  final Random _random = Random();
  double _nextSpawnInterval = GameConstants.obstacleSpawnInterval;

  double _getGravity() {
    final level = state.currentLevel;
    if (level != null) {
      return GameConstants.gravity * level.gravity;
    }
    return GameConstants.gravity;
  }

  double _getTapImpulse() {
    final level = state.currentLevel;
    if (level != null) {
      return GameConstants.tapImpulse * level.tapImpulse;
    }
    return GameConstants.tapImpulse;
  }

  double _getObstacleSpeed() {
    final level = state.currentLevel;
    if (level != null) {
      return GameConstants.obstacleSpeed * level.obstacleSpeed;
    }
    return GameConstants.obstacleSpeed;
  }

  double _getGapHeight(double screenHeight) {
    final level = state.currentLevel;
    double multiplier = 1.0;
    if (level != null) {
      multiplier = level.gapHeight;
    }
    return GameConstants.obstacleGap * multiplier / screenHeight;
  }

  double _getObstacleSpawnInterval() {
    final level = state.currentLevel;
    if (level == null) {
      return GameConstants.obstacleSpawnInterval;
    }
    // Higher density = shorter interval
    return GameConstants.obstacleSpawnInterval / level.obstacleDensity;
  }

  void _saveScoreIfNeeded() async {
    if (!_scoreSaved && state.score > 0) {
      final settings = state.settings;
      if (settings != null) {
        if (settings.mode == GameMode.classic) {
          await ProgressService.saveBestScore(GameMode.classic, state.score);
          LeaderboardService.saveScore(state.score);
        } else if (settings.mode == GameMode.challenge) {
          await ProgressService.saveBestScore(GameMode.challenge, state.score);
          LeaderboardService.saveScore(state.score);
        } else if (settings.mode == GameMode.levels && state.currentLevel != null) {
          await ProgressService.saveBestScore(
            GameMode.levels,
            state.score,
            levelId: state.currentLevel!.id,
          );
        }
      }
      _scoreSaved = true;
    }
  }

  void setGameSettings(GameSettings settings) {
    emit(state.copyWith(
      settings: settings,
      currentLevel: settings.level,
    ));
  }

  void startGame() {
    final settings = state.settings;
    if (settings == null) {
      LoggerService.error('Cannot start game without settings');
      return;
    }

    LoggerService.info('Game started with mode: ${settings.mode}');
    _scoreSaved = false;
    _obstacleIdCounter = 0;
    _lastUpdateTime = DateTime.now();
    _lastObstacleSpawnTime = DateTime.now();
    _gameStartTime = DateTime.now();
    _nextSpawnInterval = _calculateNextSpawnInterval();

    final timeRemaining = settings.timeLimit;

    emit(
      state.copyWith(
        isPlaying: true,
        isPaused: false,
        isGameOver: false,
        isLevelCompleted: false,
        airplaneY: GameConstants.airplaneStartY,
        velocityY: 0.0,
        score: 0,
        obstacles: const [],
        gameTime: 0.0,
        backgroundOffset: 0.0,
        timeRemaining: timeRemaining,
      ),
    );
  }

  void togglePause() {
    if (state.isPaused) {
      resumeGame();
    } else {
      pauseGame();
    }
  }

  void pauseGame() {
    if (state.isPaused || !state.isPlaying || state.isGameOver) return;
    LoggerService.info('Game paused');
    _lastUpdateTime = null;
    emit(state.copyWith(isPaused: true));
  }

  void resumeGame() {
    if (!state.isPaused || !state.isPlaying || state.isGameOver) return;
    LoggerService.info('Game resumed');
    _lastUpdateTime = DateTime.now();
    _lastObstacleSpawnTime = DateTime.now();
    _nextSpawnInterval = _calculateNextSpawnInterval();
    emit(state.copyWith(isPaused: false));
  }

  void restartGame() {
    LoggerService.info('Game restarted');
    startGame();
  }

  void stopGame() {
    LoggerService.info('Game stopped');
    _lastUpdateTime = null;
    _lastObstacleSpawnTime = null;
    _gameStartTime = null;
    _saveScoreIfNeeded();
    emit(state.copyWith(
      isPlaying: false,
      isPaused: false,
      obstacles: [],
      isLevelCompleted: false,
    ));
  }

  void onTap() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;

    final tapImpulse = _getTapImpulse();
    final newVelocityY = state.velocityY + tapImpulse;

    final clampedVelocityY = newVelocityY.clamp(
      GameConstants.maxUpwardVelocity,
      GameConstants.maxDownwardVelocity,
    );

    emit(state.copyWith(velocityY: clampedVelocityY));
    LoggerService.debug('Tap applied, velocity: $clampedVelocityY');
  }

  void gameOver() {
    if (state.isGameOver) return;

    LoggerService.info('Game over');
    _lastUpdateTime = null;
    _lastObstacleSpawnTime = null;
    _saveScoreIfNeeded();
    emit(state.copyWith(isGameOver: true, isPlaying: false));
  }

  void _checkLevelCompletion(int score) {
    final level = state.currentLevel;
    if (level != null && score >= level.targetScore) {
      LoggerService.info('Level ${level.id} completed');
      _saveScoreIfNeeded();
      ProgressService.completeLevel(level.id);
      emit(state.copyWith(
        isLevelCompleted: true,
        isGameOver: true,
        isPlaying: false,
      ));
    }
  }

  void updateGame(double screenWidth, double screenHeight) {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;

    final now = DateTime.now();
    if (_lastUpdateTime == null) {
      _lastUpdateTime = now;
      _lastObstacleSpawnTime = now;
      return;
    }

    final deltaTimeSeconds =
        (now.difference(_lastUpdateTime!).inMicroseconds / 1000000.0);
    _lastUpdateTime = now;

    const double maxDeltaTime = 0.1;
    final double dt = deltaTimeSeconds.clamp(0.0, maxDeltaTime);

    final gameTime = _gameStartTime != null
        ? now.difference(_gameStartTime!).inSeconds.toDouble()
        : 0.0;
    final newScore = gameTime.toInt();

    // Check time limit for challenge mode
    final settings = state.settings;
    int? timeRemaining;
    if (settings != null && settings.timeLimit != null) {
      timeRemaining = (settings.timeLimit! - newScore).clamp(0, settings.timeLimit!);
      if (timeRemaining == 0) {
        gameOver();
        return;
      }
    }

    // Check level completion
    if (settings != null && settings.mode == GameMode.levels) {
      _checkLevelCompletion(newScore);
      if (state.isLevelCompleted) {
        return;
      }
    }

    // Update airplane physics
    final gravity = _getGravity();
    double newVelocityY = state.velocityY + gravity * dt;
    newVelocityY *= GameConstants.velocityDamping;
    newVelocityY = newVelocityY.clamp(
      GameConstants.maxUpwardVelocity,
      GameConstants.maxDownwardVelocity,
    );

    final positionDeltaY = newVelocityY * dt / screenHeight;
    double newAirplaneY = state.airplaneY + positionDeltaY;
    newAirplaneY = newAirplaneY.clamp(
      GameConstants.airplaneMinY,
      GameConstants.airplaneMaxY,
    );

    if (newAirplaneY <= GameConstants.airplaneMinY ||
        newAirplaneY >= GameConstants.airplaneMaxY) {
      newVelocityY = 0.0;
      gameOver();
      return;
    }

    // Update background scroll offset
    final obstacleSpeed = _getObstacleSpeed();
    final backgroundSpeed = obstacleSpeed * dt / screenWidth;
    final newBackgroundOffset =
        (state.backgroundOffset + backgroundSpeed) % 1.0;

    // Spawn new obstacles
    final obstacles = List<Obstacle>.from(state.obstacles);

    if (obstacles.isEmpty) {
      _spawnObstacle(obstacles, screenWidth, screenHeight);
      _lastObstacleSpawnTime = now;
      _nextSpawnInterval = _calculateNextSpawnInterval();
    } else if (_lastObstacleSpawnTime != null) {
      final timeSinceLastSpawn =
          now.difference(_lastObstacleSpawnTime!).inSeconds.toDouble();
      if (timeSinceLastSpawn >= _nextSpawnInterval) {
        _spawnObstacle(obstacles, screenWidth, screenHeight);
        _lastObstacleSpawnTime = now;
        _nextSpawnInterval = _calculateNextSpawnInterval();
      }
    }

    // Update obstacles (move from right to left and handle vertical movement)
    final obstacleSpeedX = obstacleSpeed * dt / screenWidth;
    final updatedObstacles = obstacles.map((obstacle) {
      double newGapCenterY = obstacle.gapCenterY;

      // Handle vertical movement for moving obstacles
      if (obstacle.type == ObstacleType.verticalMoving &&
          obstacle.verticalVelocity != 0.0) {
        final verticalDelta = obstacle.verticalVelocity * dt;
        newGapCenterY = obstacle.gapCenterY + verticalDelta;

        // Bounce at boundaries
        final airplaneHitboxHeight =
            GameConstants.airplaneHitboxHeight / screenHeight;
        final minY = GameConstants.airplaneMinY + airplaneHitboxHeight / 2;
        final maxY = GameConstants.airplaneMaxY - airplaneHitboxHeight / 2;
        final gapHalfHeight = obstacle.gapHeight / 2;

        if (newGapCenterY - gapHalfHeight < minY ||
            newGapCenterY + gapHalfHeight > maxY) {
          // Reverse velocity and clamp position
          newGapCenterY = newGapCenterY.clamp(
            minY + gapHalfHeight,
            maxY - gapHalfHeight,
          );
        }
      }

      return obstacle.copyWith(
        x: obstacle.x - obstacleSpeedX,
        gapCenterY: newGapCenterY,
      );
    }).where((obstacle) => obstacle.x + obstacle.width > 0).toList();

    // Check collisions
    bool collision = false;
    final airplaneScreenX = GameConstants.airplaneX * screenWidth;
    final airplaneScreenY = newAirplaneY * screenHeight;
    final airplaneRect = Rect.fromLTWH(
      airplaneScreenX - GameConstants.airplaneHitboxWidth / 2,
      airplaneScreenY - GameConstants.airplaneHitboxHeight / 2,
      GameConstants.airplaneHitboxWidth,
      GameConstants.airplaneHitboxHeight,
    );

    for (final obstacle in updatedObstacles) {
      final obstacleScreenX = obstacle.x * screenWidth;
      final obstacleWidth = obstacle.width * screenWidth;

      if (obstacle.topObstacleBottomY > 0) {
        final topObstacleRect = Rect.fromLTWH(
          obstacleScreenX,
          0,
          obstacleWidth,
          obstacle.topObstacleBottomY * screenHeight,
        );
        if (airplaneRect.overlaps(topObstacleRect)) {
          collision = true;
          break;
        }
      }

      if (obstacle.bottomObstacleTopY < 1.0) {
        final bottomObstacleRect = Rect.fromLTWH(
          obstacleScreenX,
          obstacle.bottomObstacleTopY * screenHeight,
          obstacleWidth,
          (1.0 - obstacle.bottomObstacleTopY) * screenHeight,
        );
        if (airplaneRect.overlaps(bottomObstacleRect)) {
          collision = true;
          break;
        }
      }
    }

    if (collision) {
      gameOver();
      return;
    }

    emit(
      state.copyWith(
        airplaneY: newAirplaneY,
        velocityY: newVelocityY,
        score: newScore,
        obstacles: updatedObstacles,
        gameTime: gameTime,
        backgroundOffset: newBackgroundOffset,
        timeRemaining: timeRemaining,
      ),
    );
  }

  void _spawnObstacle(
    List<Obstacle> obstacles,
    double screenWidth,
    double screenHeight,
  ) {
    final level = state.currentLevel;
    final gapHeight = _getGapHeight(screenHeight);

    final airplaneHitboxHeight =
        GameConstants.airplaneHitboxHeight / screenHeight;
    final airplaneMinY = GameConstants.airplaneMinY;
    final airplaneMaxY = GameConstants.airplaneMaxY;
    final airplaneReachableMinY = airplaneMinY + airplaneHitboxHeight / 2;
    final airplaneReachableMaxY = airplaneMaxY - airplaneHitboxHeight / 2;

    final minGapCenterY = airplaneReachableMinY + gapHeight / 2;
    final maxGapCenterY = airplaneReachableMaxY - gapHeight / 2;

    if (minGapCenterY >= maxGapCenterY) {
      final gapCenterY = (airplaneReachableMinY + airplaneReachableMaxY) / 2;
      final obstacleWidth = GameConstants.obstacleWidth / screenWidth;

      ObstacleType obstacleType = ObstacleType.static;
      double verticalVelocity = 0.0;

      if (level != null && level.obstacleTypes.isNotEmpty) {
        obstacleType = level.obstacleTypes[
            _random.nextInt(level.obstacleTypes.length)];

        if (obstacleType == ObstacleType.verticalMoving) {
          // Random vertical velocity between -0.3 and 0.3 per second
          verticalVelocity = (_random.nextDouble() - 0.5) * 0.6;
        } else if (obstacleType == ObstacleType.narrowPassage) {
          // Gap height is already reduced by level multiplier
        }
      }

      final obstacle = Obstacle(
        id: 'obstacle_${_obstacleIdCounter++}',
        x: 1.0,
        gapCenterY: gapCenterY,
        width: obstacleWidth,
        gapHeight: gapHeight,
        type: obstacleType,
        verticalVelocity: verticalVelocity,
        initialGapCenterY: gapCenterY,
      );

      obstacles.add(obstacle);
      return;
    }

    final gapCenterY =
        minGapCenterY + _random.nextDouble() * (maxGapCenterY - minGapCenterY);
    final obstacleWidth = GameConstants.obstacleWidth / screenWidth;

    ObstacleType obstacleType = ObstacleType.static;
    double verticalVelocity = 0.0;

    if (level != null && level.obstacleTypes.isNotEmpty) {
      obstacleType = level.obstacleTypes[
          _random.nextInt(level.obstacleTypes.length)];

      if (obstacleType == ObstacleType.verticalMoving) {
        verticalVelocity = (_random.nextDouble() - 0.5) * 0.6;
      }
    }

    final obstacle = Obstacle(
      id: 'obstacle_${_obstacleIdCounter++}',
      x: 1.0,
      gapCenterY: gapCenterY,
      width: obstacleWidth,
      gapHeight: gapHeight,
      type: obstacleType,
      verticalVelocity: verticalVelocity,
      initialGapCenterY: gapCenterY,
    );

    obstacles.add(obstacle);
  }

  double _calculateNextSpawnInterval() {
    final baseInterval = _getObstacleSpawnInterval();
    return baseInterval +
        (_random.nextDouble() * 2 - 1) *
            GameConstants.obstacleSpawnRandomization;
  }

  @override
  Future<void> close() {
    LoggerService.info('GameCubit closed');
    _lastUpdateTime = null;
    _lastObstacleSpawnTime = null;
    _gameStartTime = null;
    return super.close();
  }
}
