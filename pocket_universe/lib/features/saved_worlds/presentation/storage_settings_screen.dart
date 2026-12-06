import 'package:go_router/go_router.dart';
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
    ListTile(leading: const Icon(Icons.delete_outline), title: const Text('Clear recovery snapshot'), subtitle: const Text('Saved worlds are not affected. Autosave may create a new snapshot.'), onTap: () async {
      final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Clear recovery snapshot?'), actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c,true), child: const Text('Clear'))]));
      if (!context.mounted || ok != true) return;
      try { await ref.read(persistenceProvider).clearRecovery(); if (context.mounted) storageMessage(context,'Recovery snapshot cleared'); } catch(e) { if (context.mounted) storageMessage(context,'Could not clear snapshot: $e'); }
    }),
    ListTile(leading: const Icon(Icons.menu_book), title: const Text('User guide'), onTap: ()=>context.push('/guide')),
    ListTile(leading: const Icon(Icons.auto_awesome), title: const Text('Replay welcome'), onTap: ()=>context.push('/welcome')),
    ListTile(leading: const Icon(Icons.info_outline), title: const Text('About and privacy'), onTap: ()=>context.push('/about')),
    const ListTile(title:Text('Local storage'),subtitle:Text('Worlds are stored on this device. Copy JSON to keep a portable backup.')),
  ]));
}
