import 'package:equatable/equatable.dart';

/// Represents a pair of obstacles (top and bottom) with a vertical gap
class Obstacle extends Equatable {
  final String id;
  final double x; // Position from left (0.0 - 1.0)
  final double gapCenterY; // Center of the gap (0.0 - 1.0)
  final double width; // Width of obstacle column
  final double gapHeight; // Height of the gap between obstacles

  const Obstacle({
    required this.id,
    required this.x,
    required this.gapCenterY,
    required this.width,
    required this.gapHeight,
  });

  /// Top obstacle bottom edge Y position
  double get topObstacleBottomY => gapCenterY - gapHeight / 2;

  /// Bottom obstacle top edge Y position
  double get bottomObstacleTopY => gapCenterY + gapHeight / 2;

  @override
  List<Object> get props => [id, x, gapCenterY, width, gapHeight];
}

