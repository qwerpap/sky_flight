import 'package:go_router/go_router.dart';
import '../../data/constants/navigation_constants.dart';
import '../../data/utils/page_transitions.dart';
import '../../../../core/services/user_service.dart';
import '../../../../features/menu/presentation/view/menu_screen.dart';
import '../../../../features/menu/presentation/view/mode_selection_screen.dart';
import '../../../../features/menu/presentation/view/level_selection_screen.dart';
import '../../../../features/game/presentation/view/game_screen.dart';
import '../../../../features/leaderboard/presentation/screens/leaderboard_screen.dart';
import '../../../../features/profile/presentation/view/onboarding_screen.dart';
import '../../../../features/profile/presentation/view/profile_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: NavigationConstants.onboarding,
    redirect: (context, state) async {
      final hasUser = await UserService.hasUser();
      final isOnboarding = state.matchedLocation == NavigationConstants.onboarding;

      if (!hasUser && !isOnboarding) {
        return NavigationConstants.onboarding;
      }

      if (hasUser && isOnboarding) {
        return NavigationConstants.menu;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: NavigationConstants.onboarding,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const OnboardingScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: NavigationConstants.menu,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const MenuScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: NavigationConstants.modeSelection,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const ModeSelectionScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: NavigationConstants.levelSelection,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const LevelSelectionScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: NavigationConstants.game,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const GameScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: NavigationConstants.leaderboard,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const LeaderboardScreen(),
          state: state,
        ),
      ),
      GoRoute(
        path: NavigationConstants.profile,
        pageBuilder: (context, state) => PageTransitions.slideTransition(
          child: const ProfileScreen(),
          state: state,
        ),
      ),
    ],
  );
}
