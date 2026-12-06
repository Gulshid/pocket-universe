import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../domain/world_snapshot.dart';
import 'persistence_provider.dart';

Future<String?> worldText(BuildContext context, String title, {String initial = '', bool multiline = false}) async {
  var value = initial;
  return showDialog<String>(context: context, builder: (c) => AlertDialog(
    title: Text(title), content: TextFormField(initialValue: initial, autofocus: true,
      maxLines: multiline ? 8 : 1, maxLength: multiline ? 1000000 : 100,
      onChanged: (text) => value = text), actions: [
      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(c, value.trim()), child: const Text('Confirm'))]));
}
void storageMessage(BuildContext context, String text) {
  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}
Future<void> saveCurrentWorld(BuildContext context, WidgetRef ref) async {
  final name = await worldText(context, 'Save universe', initial: 'My universe');
  if (!context.mounted || name == null || name.isEmpty) return;
  try {
    final snapshot = ref.read(persistenceProvider).capture(name);
    final store = await ref.read(worldStoreProvider.future);
    await store.save(snapshot); storageMessage(context, 'Universe saved');
  } catch (e) { storageMessage(context, 'Save failed: $e'); }
}
class SavedWorldsScreen extends ConsumerStatefulWidget {
  const SavedWorldsScreen({super.key});
  @override ConsumerState<SavedWorldsScreen> createState() => _SavedWorldsScreenState();
}
class _SavedWorldsScreenState extends ConsumerState<SavedWorldsScreen> {
  late Future<List<String>> _ids;
  bool _busy = false;
  @override void initState() { super.initState(); _ids = _load(); }
  Future<List<String>> _load() async => (await ref.read(worldStoreProvider.future)).listIds();
  Future<void> _action(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try { await action(); } catch (e) { if (mounted) storageMessage(context, 'Storage error: $e'); }
    finally { if (mounted) setState(() { _busy = false; _ids = _load(); }); }
  }
  Future<WorldSnapshot> _read(String id) async {
    final raw = await (await ref.read(worldStoreProvider.future)).read(id);
    if (raw == null) throw const FormatException('World not found');
    return WorldSnapshot.decode(raw);
  }
  Future<void> _open(String id) async {
    final world = await _read(id);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Open saved universe?'), content: const Text('This replaces the current in-memory simulation.'), actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: const Text('Cancel')), FilledButton(onPressed: () => Navigator.pop(c,true), child: const Text('Open'))]));
    if (!mounted || confirmed != true) return;
    ref.read(persistenceProvider).restore(world); context.go('/sandbox');
  }
  Future<void> _import() async {
    final raw = await worldText(context,'Paste universe JSON',multiline:true);
    if (!mounted || raw == null || raw.isEmpty) return;
    final world = WorldSnapshot.decode(raw);
    await (await ref.read(worldStoreProvider.future)).save(world);
    if (mounted) storageMessage(context,'Universe imported');
  }
  Future<void> _menu(String id,String action) async {
    if (action == 'delete') {
      final ok = await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Delete saved universe?'), actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Delete'))]));
      if (!mounted || ok != true) return;
      await (await ref.read(worldStoreProvider.future)).delete(id); return;
    }
    final world = await _read(id);
    if (!mounted) return;
    if (action == 'export') { await Clipboard.setData(ClipboardData(text:world.encode())); if (mounted) storageMessage(context,'JSON copied to clipboard'); }
    if (action == 'rename') {
      final name = await worldText(context,'Rename universe',initial:world.name);
      if (!mounted || name == null || name.isEmpty) return;
      await (await ref.read(worldStoreProvider.future)).save(world.renamed(name),id:id);
    }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar:AppBar(title:const Text('Saved worlds'), actions:[IconButton(tooltip:'Import JSON',onPressed:_busy?null:()=>_action(_import),icon:const Icon(Icons.file_download_outlined))]),body:Column(children:[
    if (_busy) const LinearProgressIndicator(),
    ListTile(leading:const Icon(Icons.history),title:const Text('Recover last session'),subtitle:const Text('Open the latest autosave'),onTap:_busy?null:()=>_action(()=>_open('autosave'))),
    Expanded(child:FutureBuilder<List<String>>(future:_ids,builder:(context,snapshot){
      if (snapshot.hasError) return Center(child:Text('Cannot read saved worlds: ${snapshot.error}'));
      if (!snapshot.hasData) return const Center(child:CircularProgressIndicator());
      final ids=snapshot.data!;
      if(ids.isEmpty) return const Center(child:Text('No saved worlds yet'));
      return ListView.builder(itemCount:ids.length,itemBuilder:(context,i){final id=ids[i];return FutureBuilder<WorldSnapshot>(future:_read(id),builder:(context,item)=>ListTile(
        leading:const Icon(Icons.public),title:Text(item.data?.name ?? (item.hasError?'Unreadable world':'Loading…')),
        subtitle:Text(item.hasError?'Invalid or damaged file':'${item.data?.bodies.length ?? 0} bodies'),onTap:_busy||!item.hasData?null:()=>_action(()=>_open(id)),
        trailing:PopupMenuButton<String>(enabled:!_busy,onSelected:(v)=>_action(()=>_menu(id,v)),itemBuilder:(_)=>const [PopupMenuItem(value:'rename',child:Text('Rename')),PopupMenuItem(value:'export',child:Text('Copy JSON')),PopupMenuItem(value:'delete',child:Text('Delete'))])));});
    }))]));
}
