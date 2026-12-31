import 'package:get/get.dart';
import '../../screens/alphabet_screen.dart';
import '../../screens/games_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/quiz_screen.dart';
import '../../screens/rewards_screen.dart';
import '../../screens/settings_screen.dart';
import '../../screens/splash_screen.dart';
import '../../screens/tracing_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.alphabet,
      page: () => const AlphabetScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.letter,
      page: () => const LetterDetailsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tracing,
      page: () => const TracingScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.games,
      page: () => const GamesHubScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.game,
      page: () => const GameScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.quiz,
      page: () => const QuizScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.rewards,
      page: () => const RewardsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
