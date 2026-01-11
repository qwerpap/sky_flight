import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/game/domain/models/game_mode.dart';
import 'logger_service.dart';

class ProgressService {
  ProgressService._();

  static const String _completedLevelsKey = 'completed_levels';
  static const String _unlockedModesKey = 'unlocked_modes';
  static const String _levelBestScoresKey = 'level_best_scores';
  static const String _classicBestScoreKey = 'classic_best_score';
  static const String _challengeBestScoreKey = 'challenge_best_score';

  static Future<Set<int>> getCompletedLevels() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_completedLevelsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return {};
      }
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList.map((e) => e as int).toSet();
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to get completed levels',
        e,
        stackTrace,
      );
      return {};
    }
  }

  static Future<void> completeLevel(int levelId) async {
    try {
      final completed = await getCompletedLevels();
      completed.add(levelId);
      final prefs = await SharedPreferences.getInstance();
      final jsonList = completed.toList();
      await prefs.setString(_completedLevelsKey, jsonEncode(jsonList));
      LoggerService.info('Level $levelId completed');
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to complete level',
        e,
        stackTrace,
      );
    }
  }

  static Future<int> getBestScore(GameMode mode, {int? levelId}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mode == GameMode.classic) {
        return prefs.getInt(_classicBestScoreKey) ?? 0;
      } else if (mode == GameMode.challenge) {
        return prefs.getInt(_challengeBestScoreKey) ?? 0;
      } else if (mode == GameMode.levels && levelId != null) {
        final levelScores = await _getLevelBestScores();
        return levelScores[levelId] ?? 0;
      } else {
        return 0;
      }
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to get best score',
        e,
        stackTrace,
      );
      return 0;
    }
  }

  static Future<void> saveBestScore(
    GameMode mode,
    int score, {
    int? levelId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mode == GameMode.classic) {
        final currentBest = prefs.getInt(_classicBestScoreKey) ?? 0;
        if (score > currentBest) {
          await prefs.setInt(_classicBestScoreKey, score);
          LoggerService.info('Classic best score saved: $score');
        }
      } else if (mode == GameMode.challenge) {
        final currentBest = prefs.getInt(_challengeBestScoreKey) ?? 0;
        if (score > currentBest) {
          await prefs.setInt(_challengeBestScoreKey, score);
          LoggerService.info('Challenge best score saved: $score');
        }
      } else if (mode == GameMode.levels && levelId != null) {
        final levelScores = await _getLevelBestScores();
        final currentBest = levelScores[levelId] ?? 0;
        if (score > currentBest) {
          levelScores[levelId] = score;
          await prefs.setString(
            _levelBestScoresKey,
            jsonEncode(levelScores),
          );
          LoggerService.info('Level $levelId best score saved: $score');
        }
      }
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to save best score',
        e,
        stackTrace,
      );
    }
  }

  static Future<Map<int, int>> _getLevelBestScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_levelBestScoresKey);
      if (jsonString == null || jsonString.isEmpty) {
        return {};
      }
      final Map<String, dynamic> jsonMap =
          jsonDecode(jsonString) as Map<String, dynamic>;
      return jsonMap.map((key, value) => MapEntry(int.parse(key), value as int));
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to get level best scores',
        e,
        stackTrace,
      );
      return {};
    }
  }

  static Future<Set<GameMode>> getUnlockedModes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_unlockedModesKey);
      if (jsonString == null || jsonString.isEmpty) {
        // Classic mode is unlocked by default
        return {GameMode.classic};
      }
      final List<dynamic> jsonList = jsonDecode(jsonString) as List<dynamic>;
      return jsonList
          .map((e) => GameMode.values.firstWhere(
                (mode) => mode.name == e as String,
              ))
          .toSet();
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to get unlocked modes',
        e,
        stackTrace,
      );
      return {GameMode.classic};
    }
  }

  static Future<void> unlockMode(GameMode mode) async {
    try {
      final unlocked = await getUnlockedModes();
      unlocked.add(mode);
      final prefs = await SharedPreferences.getInstance();
      final jsonList =
          unlocked.map((m) => m.name).toList();
      await prefs.setString(_unlockedModesKey, jsonEncode(jsonList));
      LoggerService.info('Mode ${mode.name} unlocked');
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to unlock mode',
        e,
        stackTrace,
      );
    }
  }

  static Future<bool> isLevelUnlocked(int levelId) async {
    if (levelId == 1) return true;
    final completed = await getCompletedLevels();
    return completed.contains(levelId - 1);
  }
}
