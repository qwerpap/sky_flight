import '../../domain/models/level.dart';
import '../../domain/models/obstacle_type.dart';

class LevelRepository {
  LevelRepository._();

  static const List<Level> _levels = [
    Level(
      id: 1,
      name: 'Beginner',
      obstacleSpeed: 0.8,
      obstacleDensity: 0.6,
      targetScore: 30,
      obstacleTypes: [ObstacleType.static],
      gravity: 0.9,
      tapImpulse: 1.1,
      gapHeight: 1.2,
    ),
    Level(
      id: 2,
      name: 'Easy Flight',
      obstacleSpeed: 0.9,
      obstacleDensity: 0.7,
      targetScore: 45,
      obstacleTypes: [ObstacleType.static],
      gravity: 0.95,
      tapImpulse: 1.05,
      gapHeight: 1.1,
    ),
    Level(
      id: 3,
      name: 'Steady',
      obstacleSpeed: 1.0,
      obstacleDensity: 0.8,
      targetScore: 60,
      obstacleTypes: [ObstacleType.static],
      gapHeight: 1.0,
    ),
    Level(
      id: 4,
      name: 'Challenging',
      obstacleSpeed: 1.1,
      obstacleDensity: 0.9,
      targetScore: 75,
      obstacleTypes: [ObstacleType.static, ObstacleType.narrowPassage],
      gapHeight: 0.9,
    ),
    Level(
      id: 5,
      name: 'Moving Obstacles',
      obstacleSpeed: 1.2,
      obstacleDensity: 0.85,
      targetScore: 90,
      obstacleTypes: [ObstacleType.static, ObstacleType.verticalMoving],
      gapHeight: 1.0,
    ),
    Level(
      id: 6,
      name: 'Tight Spaces',
      obstacleSpeed: 1.15,
      obstacleDensity: 1.0,
      targetScore: 105,
      obstacleTypes: [ObstacleType.static, ObstacleType.narrowPassage],
      gapHeight: 0.85,
    ),
    Level(
      id: 7,
      name: 'Dynamic',
      obstacleSpeed: 1.3,
      obstacleDensity: 0.9,
      targetScore: 120,
      obstacleTypes: [
        ObstacleType.static,
        ObstacleType.verticalMoving,
        ObstacleType.narrowPassage,
      ],
      gapHeight: 0.9,
    ),
    Level(
      id: 8,
      name: 'Speed Test',
      obstacleSpeed: 1.4,
      obstacleDensity: 1.1,
      targetScore: 135,
      obstacleTypes: [ObstacleType.static, ObstacleType.narrowPassage],
      gapHeight: 0.8,
    ),
    Level(
      id: 9,
      name: 'Master',
      obstacleSpeed: 1.5,
      obstacleDensity: 1.2,
      targetScore: 150,
      obstacleTypes: [
        ObstacleType.static,
        ObstacleType.verticalMoving,
        ObstacleType.narrowPassage,
      ],
      gapHeight: 0.75,
    ),
    Level(
      id: 10,
      name: 'Expert',
      obstacleSpeed: 1.6,
      obstacleDensity: 1.3,
      targetScore: 180,
      obstacleTypes: [
        ObstacleType.static,
        ObstacleType.verticalMoving,
        ObstacleType.narrowPassage,
      ],
      gapHeight: 0.7,
    ),
    Level(
      id: 11,
      name: 'Elite',
      obstacleSpeed: 1.7,
      obstacleDensity: 1.4,
      targetScore: 210,
      obstacleTypes: [
        ObstacleType.static,
        ObstacleType.verticalMoving,
        ObstacleType.narrowPassage,
      ],
      gapHeight: 0.65,
    ),
    Level(
      id: 12,
      name: 'Legendary',
      obstacleSpeed: 1.8,
      obstacleDensity: 1.5,
      targetScore: 240,
      obstacleTypes: [
        ObstacleType.static,
        ObstacleType.verticalMoving,
        ObstacleType.narrowPassage,
      ],
      gapHeight: 0.6,
    ),
  ];

  static List<Level> getAllLevels() => _levels;

  static Level? getLevelById(int id) {
    try {
      return _levels.firstWhere((level) => level.id == id);
    } catch (_) {
      return null;
    }
  }

  static int getTotalLevels() => _levels.length;
}
