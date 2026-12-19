import 'package:material_ui/material_ui.dart';

import 'src/edit_screen.dart';
import 'src/scholarship.dart';
import 'src/store.dart';

void main() {
  runApp(ScholarshipApp(store: ScholarshipStore()));
}

class ScholarshipApp extends StatelessWidget {
  const ScholarshipApp({super.key, required this.store});

  final ScholarshipStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scholarship Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: HomeScreen(store: store),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final ScholarshipStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Scholarship> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    widget.store.load().then((items) {
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    });
  }

  Future<void> _update(List<Scholarship> items) async {
    setState(() => _items = items);
    await widget.store.save(items);
  }

  Future<void> _openEditor([Scholarship? existing]) async {
    final result = await Navigator.of(context).push<Scholarship>(
      MaterialPageRoute(builder: (_) => EditScreen(existing: existing)),
    );
    if (result == null) return;
    final items = [..._items.where((s) => s.id != result.id), result];
    await _update(items);
  }

  Future<void> _delete(Scholarship s) async {
    await _update(_items.where((e) => e.id != s.id).toList());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Deleted ${s.name}'),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => _update([..._items, s]),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final items = sortForDisplay(_items);
    final open = items.where((s) => !s.status.isClosed).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scholarship Tracker'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('$open open applications'),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('Add scholarship'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'No scholarships yet.\nTap "Add scholarship" to track your first deadline.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final s = items[i];
                    return Dismissible(
                      key: ValueKey(s.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red.shade100,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        child: const Icon(Icons.delete_outline),
                      ),
                      onDismissed: (_) => _delete(s),
                      child: ListTile(
                        title: Text(s.name),
                        subtitle: Text(
                            '${s.country.isEmpty ? '' : '${s.country} · '}${s.status.label}'),
                        trailing: DeadlineChip(
                            days: s.daysLeft(today), closed: s.status.isClosed),
                        onTap: () => _openEditor(s),
                      ),
                    );
                  },
                ),
    );
  }
}

/// Shows how many days are left, in red when a deadline is close.
class DeadlineChip extends StatelessWidget {
  const DeadlineChip({super.key, required this.days, required this.closed});

  final int days;
  final bool closed;

  @override
  Widget build(BuildContext context) {
    final String text;
    final Color color;
    if (closed) {
      text = 'Done';
      color = Colors.grey.shade300;
    } else if (days < 0) {
      text = 'Passed';
      color = Colors.grey.shade300;
    } else if (days == 0) {
      text = 'Today';
      color = Colors.red.shade200;
    } else {
      text = '$days days';
      color = days <= 7 ? Colors.red.shade200 : Colors.teal.shade100;
    }
    return Chip(label: Text(text), backgroundColor: color);
  }
}
