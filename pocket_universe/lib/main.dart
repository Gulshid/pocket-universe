import 'features/saved_worlds/presentation/persistence_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  try { await container.read(persistenceProvider).loadSettings(); } catch (e) { debugPrint('Settings load failed: $e'); }
  var showWelcome = false;
  try { showWelcome = await (await container.read(worldStoreProvider.future)).read('welcome_seen') != 'true'; } catch (e) { debugPrint('Welcome preference unavailable: $e'); }
  runApp(UncontrolledProviderScope(container: container, child: PocketUniverseApp(showWelcome: showWelcome)));
}