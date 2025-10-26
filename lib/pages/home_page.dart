import 'package:flutter/material.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/services/storage_service.dart';
import 'package:personal_journal/widgets/entry_card.dart';
import 'add_entry_page.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onAddTapped;
  const HomePage({required this.onAddTapped, Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _storage = StorageService();
  List<JournalEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await _storage.readEntries();
    setState(() {
      _entries = list..sort((a,b) => b.dateTime.compareTo(a.dateTime));
      _loading = false;
    });
  }

  Future<void> _saveEntry(JournalEntry entry) async {
    final idx = _entries.indexWhere((e) => e.id == entry.id);
    if (idx >= 0) _entries[idx] = entry;
    else _entries.insert(0, entry);
    await _storage.writeEntries(_entries);
    setState((){});
  }

  Future<void> _deleteEntry(String id) async {
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx >= 0) {
      final entry = _entries.removeAt(idx);
      if (entry.imagePath != null) await _storage.deleteImage(entry.imagePath!);
      await _storage.writeEntries(_entries);
      setState((){});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Catatan dihapus')));
    }
  }

  void _openAdd([JournalEntry? existing]) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => AddEntryPage(existing: existing, onSave: (e) async {
        await _saveEntry(e);
      }),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _entries.isEmpty
                ? Center(child: Text('Belum ada catatan. Tekan tombol + untuk menambah.'))
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView.builder(
                      itemCount: _entries.length,
                      itemBuilder: (ctx, i) {
                        final e = _entries[i];
                        return EntryCard(
                          entry: e,
                          onEdit: () => _openAdd(e),
                          onDelete: () => _deleteEntry(e.id),
                        );
                      },
                    ),
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
