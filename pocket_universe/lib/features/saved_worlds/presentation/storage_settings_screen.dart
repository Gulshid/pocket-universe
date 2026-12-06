import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'persistence_provider.dart';
import 'saved_worlds_screen.dart';
class StorageSettingsScreen extends ConsumerWidget {
  const StorageSettingsScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) => Scaffold(appBar:AppBar(title:const Text('Settings')),body:ListView(children:[
    SwitchListTile(title:const Text('Automatic saving'),subtitle:const Text('Save the sandbox every 15 seconds and when leaving it.'),value:ref.watch(autosaveProvider),onChanged:(v) async {
      ref.read(autosaveProvider.notifier).setEnabled(v);
      try { await ref.read(persistenceProvider).saveSettings(); } catch(e){if(context.mounted) storageMessage(context,'Settings save failed: $e');}
    }),
    const ListTile(title:Text('Local storage'),subtitle:Text('Worlds are stored on this device. Copy JSON to keep a portable backup.')),
  ]));
}
