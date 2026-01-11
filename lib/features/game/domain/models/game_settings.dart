import 'package:equatable/equatable.dart';
import 'game_mode.dart';
import 'level.dart';

class GameSettings extends Equatable {
  final GameMode mode;
  final Level? level;
  final int? timeLimit; // For challenge mode (seconds)
  final int? attemptsLimit; // For challenge mode

  const GameSettings({
    required this.mode,
    this.level,
    this.timeLimit,
    this.attemptsLimit,
  });

  @override
  List<Object?> get props => [mode, level, timeLimit, attemptsLimit];
}
