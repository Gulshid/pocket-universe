import 'package:go_router/go_router.dart';

import '../../features/splash/presentation/splash_screen.dart';
import '../../features/guide/presentation/guide_screen.dart';
import '../../features/saved_worlds/presentation/saved_worlds_screen.dart';
import '../../features/saved_worlds/presentation/storage_settings_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/experiments/presentation/experiments_screen.dart';
import '../../features/sandbox/presentation/screens/sandbox_screen.dart';

class AppRouter {
  static GoRouter create({
    bool showWelcome = false,
  }) =>
      GoRouter(
        initialLocation: '/splash',
        routes: [
          GoRoute(
            path: '/splash',
            builder: (context, state) => SplashScreen(
              showWelcome: showWelcome,
            ),
          ),
          GoRoute(
            path: '/welcome',
            builder: (context, state) =>
                const OnboardingScreen(),
          ),
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const HomeScreen(),
          ),
          GoRoute(
            path: '/guide',
            builder: (context, state) =>
                const GuideScreen(),
          ),
          GoRoute(
            path: '/about',
            builder: (context, state) =>
                const AboutScreen(),
          ),
          GoRoute(
            path: '/privacy',
            builder: (context, state) =>
                const PrivacyScreen(),
          ),
          GoRoute(
            path: '/saved',
            builder: (context, state) =>
                const SavedWorldsScreen(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) =>
                const StorageSettingsScreen(),
          ),
          GoRoute(
            path: '/experiments',
            builder: (context, state) =>
                const ExperimentsScreen(),
          ),
          GoRoute(
            path: '/sandbox',
            name: 'sandbox',
            builder: (context, state) =>
                const SandboxScreen(),
          ),
        ],
      );
}