import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/user_service.dart';
import '../../../../core/services/logger_service.dart';
import 'user_state.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit() : super(const UserState(isLoading: true)) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      emit(state.copyWith(isLoading: true, error: null));
      final user = await UserService.getCurrentUser();
      emit(state.copyWith(
        user: user,
        isLoading: false,
      ));
      LoggerService.info('User loaded: ${user?.nickname ?? 'none'}');
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to load user',
        e,
        stackTrace,
      );
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load user',
      ));
    }
  }

  Future<bool> setNickname(String nickname) async {
    if (nickname.trim().isEmpty) {
      emit(state.copyWith(error: 'Nickname cannot be empty'));
      return false;
    }

    if (nickname.trim().length > 20) {
      emit(state.copyWith(error: 'Nickname must be 20 characters or less'));
      return false;
    }

    try {
      emit(state.copyWith(isLoading: true, error: null));
      final success = await UserService.updateNickname(nickname.trim());

      if (success) {
        final updatedUser = await UserService.getCurrentUser();
        emit(state.copyWith(
          user: updatedUser,
          isLoading: false,
        ));
        LoggerService.info('Nickname updated: $nickname');
        return true;
      } else {
        emit(state.copyWith(
          isLoading: false,
          error: 'Failed to save nickname',
        ));
        return false;
      }
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to set nickname',
        e,
        stackTrace,
      );
      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to set nickname',
      ));
      return false;
    }
  }

  Future<void> updateLastPlayedAt() async {
    try {
      await UserService.updateLastPlayedAt();
      final updatedUser = await UserService.getCurrentUser();
      if (updatedUser != null) {
        emit(state.copyWith(user: updatedUser));
      }
    } catch (e, stackTrace) {
      LoggerService.error(
        'Failed to update last played at',
        e,
        stackTrace,
      );
    }
  }

  Future<void> refresh() async {
    await _loadUser();
  }
}
