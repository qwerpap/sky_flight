import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';
import '../../../../core/constants/menu_constants.dart';
import '../cubit/user_cubit.dart';
import '../cubit/user_state.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nicknameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final nickname = _nicknameController.text.trim();
      context.read<UserCubit>().setNickname(nickname).then((success) {
        if (success && mounted) {
          context.go(NavigationConstants.menu);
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
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MenuConstants.horizontalPadding,
            ),
            child: BlocListener<UserCubit, UserState>(
              listener: (context, state) {
                if (state.error != null && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.error!),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryColor.withOpacity(0.2),
                      border: Border.all(
                        color: AppColors.primaryColor,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryColor.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppColors.primaryColor,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Welcome to Sky Flight',
                    style: AppFonts.displayLarge.copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.whiteColor,
                      letterSpacing: 1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Enter your nickname to start playing',
                    style: AppFonts.bodyMedium.copyWith(
                      fontSize: 16,
                      color: AppColors.greyColor,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 48),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nicknameController,
                          style: AppFonts.bodyLarge.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 18,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter nickname',
                            hintStyle: AppFonts.bodyMedium.copyWith(
                              color: AppColors.greyColor.withOpacity(0.5),
                            ),
                            filled: true,
                            fillColor: AppColors.dialogBackgroundDark
                                .withOpacity(0.6),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                MenuConstants.buttonBorderRadius,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.primaryColor.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                MenuConstants.buttonBorderRadius,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.primaryColor.withOpacity(0.3),
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                MenuConstants.buttonBorderRadius,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.primaryColor,
                                width: 2,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                          ),
                          textCapitalization: TextCapitalization.words,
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
                          onFieldSubmitted: (_) => _handleSubmit(),
                        ),
                        const SizedBox(height: 32),
                        BlocBuilder<UserCubit, UserState>(
                          builder: (context, state) {
                            return SizedBox(
                              width: double.infinity,
                              height: MenuConstants.playButtonHeight,
                              child: ElevatedButton(
                                onPressed: state.isLoading
                                    ? null
                                    : _handleSubmit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                  disabledBackgroundColor:
                                      AppColors.greyColor.withOpacity(0.3),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      MenuConstants.buttonBorderRadius,
                                    ),
                                  ),
                                  elevation: 8,
                                  shadowColor:
                                      AppColors.primaryColor.withOpacity(0.4),
                                ),
                                child: state.isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            AppColors.whiteColor,
                                          ),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.check_rounded,
                                            color: AppColors.whiteColor,
                                            size: 28,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Start Playing',
                                            style: AppFonts.headlineLarge
                                                .copyWith(
                                              color: AppColors.whiteColor,
                                              fontSize:
                                                  MenuConstants.playButtonFontSize,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
