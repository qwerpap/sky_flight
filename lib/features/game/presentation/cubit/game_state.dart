import 'package:equatable/equatable.dart';
import '../../domain/models/obstacle.dart';

class GameState extends Equatable {
  final double airplaneY; // Vertical position from top (0.0 - 1.0)
  final double velocityY; // Vertical velocity in px/s
  final int score; // Score in seconds
  final bool isPlaying;
  final bool isPaused;
  final bool isGameOver;
  final List<Obstacle> obstacles;
  final double gameTime; // Time in seconds since game started
  final double backgroundOffset; // Horizontal background scroll offset

  const GameState({
    this.airplaneY = 0.5,
    this.velocityY = 0.0,
    this.score = 0,
    this.isPlaying = false,
    this.isPaused = false,
    this.isGameOver = false,
    this.obstacles = const [],
    this.gameTime = 0.0,
    this.backgroundOffset = 0.0,
  });

  GameState copyWith({
    double? airplaneY,
    double? velocityY,
    int? score,
    bool? isPlaying,
    bool? isPaused,
    bool? isGameOver,
    List<Obstacle>? obstacles,
    double? gameTime,
    double? backgroundOffset,
  }) {
    return GameState(
      airplaneY: airplaneY ?? this.airplaneY,
      velocityY: velocityY ?? this.velocityY,
      score: score ?? this.score,
      isPlaying: isPlaying ?? this.isPlaying,
      isPaused: isPaused ?? this.isPaused,
      isGameOver: isGameOver ?? this.isGameOver,
      obstacles: obstacles ?? this.obstacles,
      gameTime: gameTime ?? this.gameTime,
      backgroundOffset: backgroundOffset ?? this.backgroundOffset,
    );
  }

  @override
  List<Object> get props => [
    airplaneY,
    velocityY,
    score,
    isPlaying,
    isPaused,
    isGameOver,
    obstacles,
    gameTime,
    backgroundOffset,
  ];
}
