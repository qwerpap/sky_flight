import 'package:shared_preferences/shared_preferences.dart';
import '../../features/profile/domain/models/user.dart';
import 'logger_service.dart';

class UserService {
  UserService._();

  static const String _nicknameKey = 'user_nickname';
  static const String _createdAtKey = 'user_created_at';
  static const String _lastPlayedAtKey = 'user_last_played_at';

  static Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final nickname = prefs.getString(_nicknameKey);

      if (nickname == null || nickname.isEmpty) {
        return null;
      }

      final createdAtMillis = prefs.getInt(_createdAtKey);
      final lastPlayedAtMillis = prefs.getInt(_lastPlayedAtKey);

      return User(
        nickname: nickname,
        createdAt: createdAtMillis != null
            ? DateTime.fromMillisecondsSinceEpoch(createdAtMillis)
            : DateTime.now(),
        lastPlayedAt: lastPlayedAtMillis != null
            ? DateTime.fromMillisecondsSinceEpoch(lastPlayedAtMillis)
            : null,
      );
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to get current user',
        e,
        stackTrace,
      );
      return null;
    }
  }

  static Future<bool> saveUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_nicknameKey, user.nickname);
      await prefs.setInt(
        _createdAtKey,
        user.createdAt.millisecondsSinceEpoch,
      );
      if (user.lastPlayedAt != null) {
        await prefs.setInt(
          _lastPlayedAtKey,
          user.lastPlayedAt!.millisecondsSinceEpoch,
        );
      }
      LoggerService.info('User saved: ${user.nickname}');
      return true;
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to save user',
        e,
        stackTrace,
      );
      return false;
    }
  }

  static Future<bool> updateNickname(String nickname) async {
    try {
      final user = await getCurrentUser();
      if (user == null) {
        final newUser = User(
          nickname: nickname,
          createdAt: DateTime.now(),
        );
        return await saveUser(newUser);
      }

      final updatedUser = user.copyWith(nickname: nickname);
      return await saveUser(updatedUser);
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to update nickname',
        e,
        stackTrace,
      );
      return false;
    }
  }

  static Future<void> updateLastPlayedAt() async {
    try {
      final user = await getCurrentUser();
      if (user != null) {
        final updatedUser = user.copyWith(lastPlayedAt: DateTime.now());
        await saveUser(updatedUser);
      }
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to update last played at',
        e,
        stackTrace,
      );
    }
  }

  static Future<bool> hasUser() async {
    try {
      final user = await getCurrentUser();
      return user != null;
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to check if user exists',
        e,
        stackTrace,
      );
      return false;
    }
  }
}
