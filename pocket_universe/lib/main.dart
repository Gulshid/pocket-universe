import 'features/saved_worlds/presentation/persistence_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  try { await container.read(persistenceProvider).loadSettings(); } catch (e) { debugPrint('Settings load failed: $e'); }
  runApp(UncontrolledProviderScope(container: container, child: const PocketUniverseApp()));
}