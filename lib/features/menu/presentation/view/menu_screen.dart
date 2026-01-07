import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/menu_constants.dart';
import '../../../../core/constants/image_source.dart';
import '../../../../core/navigation/data/constants/navigation_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_fonts.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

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
                top: screenSize.height * 0.1,
                right: -screenSize.width * 0.2,
                child: Opacity(
                  opacity: 0.15,
                  child: Image.asset(
                    ImageSource.plane,
                    width: 200,
                    height: 200,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              // Main content
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: MenuConstants.horizontalPadding,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 60),
                    // Airplane icon
                    Container(
                      width: 120,
                      height: 120,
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
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Image.asset(
                          ImageSource.plane,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Title
                    Text(
                      'Sky Flight',
                      style: AppFonts.displayLarge.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.whiteColor,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Subtitle
                    Text(
                      'Fly through the night sky',
                      style: AppFonts.bodyMedium.copyWith(
                        fontSize: 16,
                        color: AppColors.greyColor,
                        letterSpacing: 1,
                      ),
                    ),
                    const Spacer(),
                    // Play button
                    Container(
                      width: double.infinity,
                      height: MenuConstants.playButtonHeight,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.dialogButtonPrimary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(
                          MenuConstants.buttonBorderRadius,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor.withOpacity(0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            context.go(NavigationConstants.game);
                          },
                          borderRadius: BorderRadius.circular(
                            MenuConstants.buttonBorderRadius,
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.play_arrow_rounded,
                                  color: AppColors.whiteColor,
                                  size: 28,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Start Flight',
                                  style: AppFonts.headlineLarge.copyWith(
                                    color: AppColors.whiteColor,
                                    fontSize: MenuConstants.playButtonFontSize,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: MenuConstants.buttonSpacing),
                    // Leaderboard button
                    Container(
                      width: double.infinity,
                      height: MenuConstants.secondaryButtonHeight,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          MenuConstants.buttonBorderRadius,
                        ),
                        border: Border.all(
                          color: AppColors.primaryColor.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            context.push(NavigationConstants.leaderboard);
                          },
                          borderRadius: BorderRadius.circular(
                            MenuConstants.buttonBorderRadius,
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.emoji_events_rounded,
                                  color: AppColors.primaryColor,
                                  size: MenuConstants.buttonIconSize,
                                ),
                                const SizedBox(
                                  width: MenuConstants.buttonIconSpacing,
                                ),
                                Text(
                                  'Records',
                                  style: AppFonts.headlineMedium.copyWith(
                                    color: AppColors.primaryColor,
                                    fontSize:
                                        MenuConstants.secondaryButtonFontSize,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
