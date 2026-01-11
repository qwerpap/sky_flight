enum GameMode {
  classic,
  levels,
  challenge;

  String get displayName {
    switch (this) {
      case GameMode.classic:
        return 'Classic';
      case GameMode.levels:
        return 'Levels';
      case GameMode.challenge:
        return 'Challenge';
    }
  }

  String get description {
    switch (this) {
      case GameMode.classic:
        return 'Endless flight, collect points';
      case GameMode.levels:
        return 'Complete levels';
      case GameMode.challenge:
        return 'Limited time or attempts';
    }
  }
}
