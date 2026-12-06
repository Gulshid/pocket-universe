import '../../features/saved_worlds/presentation/saved_worlds_screen.dart';
import '../../features/saved_worlds/presentation/storage_settings_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/experiments/presentation/experiments_screen.dart';
import 'package:go_router/go_router.dart';

import '../../features/sandbox/presentation/screens/sandbox_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/saved', builder: (context, state) => const SavedWorldsScreen()),
      GoRoute(path: '/settings', builder: (context, state) => const StorageSettingsScreen()),
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/experiments', builder: (context, state) => const ExperimentsScreen()),
      GoRoute(
        path: '/sandbox',
        name: 'sandbox',
        builder: (context, state) => const SandboxScreen(),
      ),
    ],
  );
}