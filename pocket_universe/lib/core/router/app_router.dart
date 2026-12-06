import 'package:go_router/go_router.dart';

import '../../features/sandbox/presentation/screens/sandbox_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/sandbox',
    routes: [
      GoRoute(
        path: '/sandbox',
        name: 'sandbox',
        builder: (context, state) => const SandboxScreen(),
      ),
    ],
  );
}