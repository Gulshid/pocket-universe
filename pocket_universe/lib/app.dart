import 'package:flutter/material.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class PocketUniverseApp extends StatefulWidget {
  final bool showWelcome;
  const PocketUniverseApp({super.key, this.showWelcome = false});
  @override
  State<PocketUniverseApp> createState() => _PocketUniverseAppState();
}

class _PocketUniverseAppState extends State<PocketUniverseApp> {
  late final _router = AppRouter.create(showWelcome: widget.showWelcome);
  @override
  void dispose() { _router.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'PocketUniverse',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,

      routerConfig: _router,
    );
  }
}