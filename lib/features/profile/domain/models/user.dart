import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String nickname;
  final DateTime createdAt;
  final DateTime? lastPlayedAt;

  const User({
    required this.nickname,
    required this.createdAt,
    this.lastPlayedAt,
  });

  @override
  List<Object?> get props => [nickname, createdAt, lastPlayedAt];

  User copyWith({
    String? nickname,
    DateTime? createdAt,
    DateTime? lastPlayedAt,
  }) {
    return User(
      nickname: nickname ?? this.nickname,
      createdAt: createdAt ?? this.createdAt,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }
}
