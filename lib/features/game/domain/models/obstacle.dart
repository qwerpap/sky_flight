import 'package:equatable/equatable.dart';
import 'obstacle_type.dart';

/// Represents a pair of obstacles (top and bottom) with a vertical gap
class Obstacle extends Equatable {
  final String id;
  final double x; // Position from left (0.0 - 1.0)
  final double gapCenterY; // Center of the gap (0.0 - 1.0)
  final double width; // Width of obstacle column
  final double gapHeight; // Height of the gap between obstacles
  final ObstacleType type;
  final double verticalVelocity; // For vertical moving obstacles (0.0 - 1.0 per second)
  final double initialGapCenterY; // Original gap center for vertical movement

  const Obstacle({
    required this.id,
    required this.x,
    required this.gapCenterY,
    required this.width,
    required this.gapHeight,
    this.type = ObstacleType.static,
    this.verticalVelocity = 0.0,
    required this.initialGapCenterY,
  });

  /// Top obstacle bottom edge Y position
  double get topObstacleBottomY => gapCenterY - gapHeight / 2;

  /// Bottom obstacle top edge Y position
  double get bottomObstacleTopY => gapCenterY + gapHeight / 2;

  Obstacle copyWith({
    String? id,
    double? x,
    double? gapCenterY,
    double? width,
    double? gapHeight,
    ObstacleType? type,
    double? verticalVelocity,
    double? initialGapCenterY,
  }) {
    return Obstacle(
      id: id ?? this.id,
      x: x ?? this.x,
      gapCenterY: gapCenterY ?? this.gapCenterY,
      width: width ?? this.width,
      gapHeight: gapHeight ?? this.gapHeight,
      type: type ?? this.type,
      verticalVelocity: verticalVelocity ?? this.verticalVelocity,
      initialGapCenterY: initialGapCenterY ?? this.initialGapCenterY,
    );
  }

  @override
  List<Object> get props => [
        id,
        x,
        gapCenterY,
        width,
        gapHeight,
        type,
        verticalVelocity,
        initialGapCenterY,
      ];
}

