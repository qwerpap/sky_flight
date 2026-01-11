import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/services/progress_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/constants/menu_constants.dart';
import '../../../game/domain/models/game_mode.dart';
import '../cubit/user_cubit.dart';
import '../cubit/user_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nicknameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isEditingNickname = false;
  Map<GameMode, int> _bestScores = {};
  int _completedLevelsCount = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoadingStats = true;
    });

    final classicBest = await ProgressService.getBestScore(GameMode.classic);
    final challengeBest = await ProgressService.getBestScore(GameMode.challenge);
    final completedLevels = await ProgressService.getCompletedLevels();

    setState(() {
      _bestScores = {
        if (classicBest > 0) GameMode.classic: classicBest,
        if (challengeBest > 0) GameMode.challenge: challengeBest,
      };
      _completedLevelsCount = completedLevels.length;
      _isLoadingStats = false;
    });
  }

  void _startEditingNickname(String currentNickname) {
    setState(() {
      _isEditingNickname = true;
      _nicknameController.text = currentNickname;
    });
  }

  void _cancelEditing() {
    setState(() {
      _isEditingNickname = false;
      _nicknameController.clear();
    });
  }

  void _saveNickname() {
    if (_formKey.currentState?.validate() ?? false) {
      final nickname = _nicknameController.text.trim();
      context.read<UserCubit>().setNickname(nickname).then((success) {
        if (success && mounted) {
          setState(() {
            _isEditingNickname = false;
            _nicknameController.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Nickname updated'),
              backgroundColor: AppColors.primaryColor,
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: AppColors.whiteColor,
                        size: 28,
                      ),
                      onPressed: () {
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(NavigationConstants.menu);
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Profile',
                      style: AppFonts.headlineLarge.copyWith(
                        color: AppColors.whiteColor,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<UserCubit, UserState>(
                  builder: (context, userState) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MenuConstants.horizontalPadding,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          _buildNicknameSection(userState),
                          const SizedBox(height: 32),
                          _buildStatisticsSection(),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNicknameSection(UserState userState) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor.withOpacity(0.3),
            AppColors.primaryColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(MenuConstants.buttonBorderRadius),
        border: Border.all(
          color: AppColors.primaryColor.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.primaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nickname',
                        style: AppFonts.bodyMedium.copyWith(
                          color: AppColors.greyColor,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (!_isEditingNickname)
                        Text(
                          userState.displayName,
                          style: AppFonts.headlineMedium.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      else
                        Form(
                          key: _formKey,
                          child: TextFormField(
                            controller: _nicknameController,
                            style: AppFonts.headlineMedium.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              filled: true,
                              fillColor: AppColors.dialogBackgroundDark
                                  .withOpacity(0.6),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.primaryColor.withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(
                                  color: AppColors.primaryColor.withOpacity(0.5),
                                  width: 2,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                  color: AppColors.primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                            maxLength: 20,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nickname is required';
                              }
                              if (value.trim().length < 2) {
                                return 'Nickname must be at least 2 characters';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) => _saveNickname(),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!_isEditingNickname)
                  IconButton(
                    icon: const Icon(
                      Icons.edit_rounded,
                      color: AppColors.primaryColor,
                      size: 24,
                    ),
                    onPressed: () =>
                        _startEditingNickname(userState.displayName),
                  )
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.check_rounded,
                          color: AppColors.primaryColor,
                          size: 24,
                        ),
                        onPressed: _saveNickname,
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.greyColor,
                          size: 24,
                        ),
                        onPressed: _cancelEditing,
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsSection() {
    if (_isLoadingStats) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.primaryColor,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
          style: AppFonts.headlineMedium.copyWith(
            color: AppColors.whiteColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        _buildStatCard(
          icon: Icons.all_inclusive_rounded,
          title: 'Classic Best',
          value: _bestScores[GameMode.classic] != null
              ? '${_bestScores[GameMode.classic]} seconds'
              : 'No score yet',
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          icon: Icons.timer_rounded,
          title: 'Challenge Best',
          value: _bestScores[GameMode.challenge] != null
              ? '${_bestScores[GameMode.challenge]} seconds'
              : 'No score yet',
        ),
        const SizedBox(height: 12),
        _buildStatCard(
          icon: Icons.stairs_rounded,
          title: 'Completed Levels',
          value: '$_completedLevelsCount levels',
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.dialogBackgroundDark.withOpacity(0.6),
        borderRadius: BorderRadius.circular(MenuConstants.buttonBorderRadius),
        border: Border.all(
          color: AppColors.dialogBorderColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppColors.primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.greyColor,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: AppFonts.headlineMedium.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
