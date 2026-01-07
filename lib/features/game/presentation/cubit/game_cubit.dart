import 'dart:math';
import 'dart:ui';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/game_constants.dart';
import '../../../../core/services/leaderboard_service.dart';
import '../../../../core/services/logger_service.dart';
import '../../domain/models/obstacle.dart';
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

  void _saveScoreIfNeeded() {
    if (!_scoreSaved && state.score > 0) {
      LeaderboardService.saveScore(state.score);
      _scoreSaved = true;
    }
  }

  /// Start the game - reset all positions and state
  void startGame() {
    LoggerService.info('Game started');
    _scoreSaved = false;
    _obstacleIdCounter = 0;
    _lastUpdateTime = DateTime.now();
    _lastObstacleSpawnTime = DateTime.now();
    _gameStartTime = DateTime.now();
    _nextSpawnInterval = _calculateNextSpawnInterval();
    
    emit(
      state.copyWith(
        isPlaying: true,
        isPaused: false,
        isGameOver: false,
        airplaneY: GameConstants.airplaneStartY,
        velocityY: 0.0,
        score: 0,
        obstacles: const [],
        gameTime: 0.0,
        backgroundOffset: 0.0,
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
    emit(state.copyWith(isPlaying: false, isPaused: false, obstacles: []));
  }

  /// Apply upward impulse when player taps the screen
  void onTap() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;

    // Apply tap impulse: add upward velocity
    final newVelocityY = state.velocityY + GameConstants.tapImpulse;

    // Clamp velocity to max upward speed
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

  /// Main game update loop - called every frame
  /// Updates physics, obstacles, collisions, and score
  void updateGame(double screenWidth, double screenHeight) {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;

    final now = DateTime.now();
    if (_lastUpdateTime == null) {
      _lastUpdateTime = now;
      _lastObstacleSpawnTime = now;
      return;
    }

    // Calculate delta time in seconds for frame-rate independent physics
    final deltaTimeSeconds =
        (now.difference(_lastUpdateTime!).inMicroseconds / 1000000.0);
    _lastUpdateTime = now;

    // Clamp delta time to prevent large jumps (e.g., when app resumes)
    const double maxDeltaTime = 0.1;
    final double dt = deltaTimeSeconds.clamp(0.0, maxDeltaTime);

    // Update game time and score
    final gameTime = _gameStartTime != null
        ? now.difference(_gameStartTime!).inSeconds.toDouble()
        : 0.0;
    final newScore = gameTime.toInt();

    // Update airplane physics
    // Apply gravity: v = v0 + a * t
    double newVelocityY = state.velocityY + GameConstants.gravity * dt;

    // Apply velocity damping for smoothness (prevents explosive accumulation)
    // Damping is applied per frame, so we need to account for frame rate
    // Using exponential damping: v = v * damping^dt, but simplified for 60fps
    newVelocityY *= GameConstants.velocityDamping;

    // Clamp velocity to max limits
    newVelocityY = newVelocityY.clamp(
      GameConstants.maxUpwardVelocity,
      GameConstants.maxDownwardVelocity,
    );

    // Update position: y = y0 + v * t
    // Convert velocity (px/s) to relative position change (0.0 - 1.0)
    final positionDeltaY = newVelocityY * dt / screenHeight;
    double newAirplaneY = state.airplaneY + positionDeltaY;

    // Clamp airplane position to screen boundaries
    newAirplaneY = newAirplaneY.clamp(
      GameConstants.airplaneMinY,
      GameConstants.airplaneMaxY,
    );

    // If airplane hits top or bottom, stop vertical velocity
    if (newAirplaneY <= GameConstants.airplaneMinY ||
        newAirplaneY >= GameConstants.airplaneMaxY) {
      newVelocityY = 0.0;
      // Check if hit boundary = game over
      gameOver();
      return;
    }

    // Update background scroll offset
    final backgroundSpeed = GameConstants.obstacleSpeed * dt / screenWidth;
    final newBackgroundOffset =
        (state.backgroundOffset + backgroundSpeed) % 1.0;

    // Spawn new obstacles with randomized intervals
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

    // Update obstacles (move from right to left)
    final obstacleSpeedX = GameConstants.obstacleSpeed * dt / screenWidth;
    final updatedObstacles = obstacles
        .map(
          (obstacle) => Obstacle(
            id: obstacle.id,
            x: obstacle.x - obstacleSpeedX,
            gapCenterY: obstacle.gapCenterY,
            width: obstacle.width,
            gapHeight: obstacle.gapHeight,
          ),
        )
        .where(
          (obstacle) => obstacle.x + obstacle.width > 0,
        ) // Remove off-screen obstacles
        .toList();

    // Check collisions between airplane and obstacles
    // Use larger hitbox for more forgiving collisions (visual size stays the same)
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
      final obstacleWidth = obstacle.width;

      // Top obstacle (from top of screen to gap top)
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

      // Bottom obstacle (from gap bottom to bottom of screen)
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
      ),
    );
  }

  /// Spawn a new obstacle pair with a vertical gap
  void _spawnObstacle(
    List<Obstacle> obstacles,
    double screenWidth,
    double screenHeight,
  ) {
    final gapHeight = GameConstants.obstacleGap / screenHeight;
    
    // Calculate airplane hitbox bounds in relative coordinates (0.0 - 1.0)
    final airplaneHitboxHeight = GameConstants.airplaneHitboxHeight / screenHeight;
    final airplaneMinY = GameConstants.airplaneMinY;
    final airplaneMaxY = GameConstants.airplaneMaxY;
    
    // Airplane can reach from (minY + hitboxHeight/2) to (maxY - hitboxHeight/2)
    // to ensure the entire hitbox stays within screen bounds
    final airplaneReachableMinY = airplaneMinY + airplaneHitboxHeight / 2;
    final airplaneReachableMaxY = airplaneMaxY - airplaneHitboxHeight / 2;
    
    // Gap must be accessible: 
    // - Top obstacle bottom edge must be above airplane's minimum reachable position
    // - Bottom obstacle top edge must be below airplane's maximum reachable position
    // This ensures the airplane can physically pass through the gap
    
    // Calculate valid gap center range
    // Top obstacle bottom: gapCenterY - gapHeight/2 must be >= airplaneReachableMinY
    // Bottom obstacle top: gapCenterY + gapHeight/2 must be <= airplaneReachableMaxY
    final minGapCenterY = airplaneReachableMinY + gapHeight / 2;
    final maxGapCenterY = airplaneReachableMaxY - gapHeight / 2;
    
    // Ensure valid range (gap must fit within reachable area)
    if (minGapCenterY >= maxGapCenterY) {
      // If gap is too large or reachable area too small, center it
      final gapCenterY = (airplaneReachableMinY + airplaneReachableMaxY) / 2;
      final obstacleWidth = GameConstants.obstacleWidth / screenWidth;
      
      final obstacle = Obstacle(
        id: 'obstacle_${_obstacleIdCounter++}',
        x: 1.0,
        gapCenterY: gapCenterY,
        width: obstacleWidth,
        gapHeight: gapHeight,
      );
      
      obstacles.add(obstacle);
      return;
    }
    
    // Random gap center position within valid range
    final gapCenterY =
        minGapCenterY + _random.nextDouble() * (maxGapCenterY - minGapCenterY);

    final obstacleWidth = GameConstants.obstacleWidth / screenWidth;

    final obstacle = Obstacle(
      id: 'obstacle_${_obstacleIdCounter++}',
      x: 1.0, // Start from right edge (off-screen) so obstacles are visible before they approach
      gapCenterY: gapCenterY,
      width: obstacleWidth,
      gapHeight: gapHeight,
    );

    obstacles.add(obstacle);
  }

  double _calculateNextSpawnInterval() {
    return GameConstants.obstacleSpawnInterval +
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
