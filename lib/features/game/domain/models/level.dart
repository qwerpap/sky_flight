import 'package:equatable/equatable.dart';
import 'obstacle_type.dart';

class Level extends Equatable {
  final int id;
  final String name;
  final double obstacleSpeed; // Multiplier for base obstacle speed
  final double obstacleDensity; // Obstacles per second
  final int targetScore;
  final List<ObstacleType> obstacleTypes;
  final double gravity; // Gravity multiplier
  final double tapImpulse; // Tap impulse multiplier
  final double gapHeight; // Gap height multiplier

  const Level({
    required this.id,
    required this.name,
    required this.obstacleSpeed,
    required this.obstacleDensity,
    required this.targetScore,
    required this.obstacleTypes,
    this.gravity = 1.0,
    this.tapImpulse = 1.0,
    this.gapHeight = 1.0,
  });

  @override
  List<Object> get props => [
        id,
        name,
        obstacleSpeed,
        obstacleDensity,
        targetScore,
        obstacleTypes,
        gravity,
        tapImpulse,
        gapHeight,
      ];
}
