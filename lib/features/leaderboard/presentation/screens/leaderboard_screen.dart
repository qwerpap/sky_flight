import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/menu_constants.dart';
import '../../../../core/constants/image_source.dart';
import '../../../../core/services/leaderboard_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../profile/presentation/cubit/user_cubit.dart';
import '../../../profile/presentation/cubit/user_state.dart';
import '../../domain/models/score_record.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              AppColors.skyBlueDark,
              AppColors.skyBlueMedium,
              AppColors.skyBlueLight,
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative airplane in background
              Positioned(
                top: screenSize.height * 0.15,
                left: -screenSize.width * 0.15,
                child: Opacity(
                  opacity: 0.1,
                  child: Image.asset(
                    ImageSource.plane,
                    width: 180,
                    height: 180,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              // Main content
              Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.primaryColor.withOpacity(0.5),
                              width: 2,
                            ),
                          ),
                          child: IconButton(
                            onPressed: () => context.pop(),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              color: AppColors.primaryColor,
                              size: 24,
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'Records',
                            style: AppFonts.displayLarge,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  // Leaderboard content
                  Expanded(
                    child: FutureBuilder<List<ScoreRecord>>(
                      future: LeaderboardService.getLeaderboard(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 64,
                                  color: AppColors.greyColor.withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Ошибка загрузки',
                                  style: AppFonts.headlineMedium.copyWith(
                                    color: AppColors.greyColor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        final records = snapshot.data ?? [];

                        if (records.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.primaryColor.withOpacity(
                                      0.1,
                                    ),
                                    border: Border.all(
                                      color: AppColors.primaryColor.withOpacity(
                                        0.3,
                                      ),
                                      width: 2,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.emoji_events_outlined,
                                    size: 48,
                                    color: AppColors.primaryColor.withOpacity(
                                      0.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  'Нет рекордов',
                                  style: AppFonts.headlineLarge.copyWith(
                                    color: AppColors.whiteColor,
                                    fontSize: 24,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Сыграйте, чтобы установить рекорд',
                                  style: AppFonts.bodyMedium.copyWith(
                                    color: AppColors.greyColor,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: MenuConstants.horizontalPadding,
                            vertical: 8,
                          ),
                          itemCount: records.length,
                          itemBuilder: (context, index) {
                            final record = records[index];
                            final isTopThree = index < 3;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(
                                color: AppColors.dialogBackgroundDark
                                    .withOpacity(0.6),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isTopThree
                                      ? AppColors.primaryColor.withOpacity(0.5)
                                      : AppColors.dialogBorderColor.withOpacity(
                                          0.3,
                                        ),
                                  width: isTopThree ? 2 : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: isTopThree
                                        ? AppColors.primaryColor.withOpacity(
                                            0.2,
                                          )
                                        : Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Row(
                                  children: [
                                    // Rank indicator
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: isTopThree
                                            ? LinearGradient(
                                                colors: [
                                                  AppColors.primaryColor,
                                                  AppColors.dialogButtonPrimary,
                                                ],
                                              )
                                            : null,
                                        color: isTopThree
                                            ? null
                                            : AppColors.dialogBorderColor
                                                  .withOpacity(0.3),
                                      ),
                                      child: Center(
                                        child: isTopThree
                                            ? Text(
                                                '${index + 1}',
                                                style: AppFonts.headlineLarge
                                                    .copyWith(
                                                      color:
                                                          AppColors.whiteColor,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 20,
                                                    ),
                                              )
                                            : Text(
                                                '${index + 1}',
                                                style: AppFonts.headlineMedium
                                                    .copyWith(
                                                      color:
                                                          AppColors.greyColor,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    // Score text
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          BlocBuilder<UserCubit, UserState>(
                                            builder: (context, userState) {
                                              return Text(
                                                '${userState.displayName} - ${record.score}',
                                                style: AppFonts.displayMedium
                                                    .copyWith(
                                                      fontSize: 22,
                                                      fontWeight: FontWeight.bold,
                                                      color: isTopThree
                                                          ? AppColors.primaryColor
                                                          : AppColors.whiteColor,
                                                    ),
                                              );
                                            },
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _formatDate(record.timestamp),
                                            style: AppFonts.bodySmall.copyWith(
                                              color: AppColors.greyColor,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Trophy icon for top 3
                                    if (isTopThree)
                                      Icon(
                                        Icons.emoji_events_rounded,
                                        color: AppColors.primaryColor,
                                        size: 32,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Только что';
        }
        return '${difference.inMinutes}м назад';
      }
      return '${difference.inHours}ч назад';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}д назад';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }
}
