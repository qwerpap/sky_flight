enum ObstacleType {
  static,
  verticalMoving,
  narrowPassage;

  String get displayName {
    switch (this) {
      case ObstacleType.static:
        return 'Static';
      case ObstacleType.verticalMoving:
        return 'Moving';
      case ObstacleType.narrowPassage:
        return 'Narrow';
    }
  }
}
