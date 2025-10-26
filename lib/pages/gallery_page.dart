import 'dart:io';
import 'package:flutter/material.dart';
import 'package:personal_journal/services/storage_service.dart';
import 'package:personal_journal/models/journal_entry.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({Key? key}) : super(key: key);

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final _storage = StorageService();
  List<JournalEntry> _entriesWithImages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final all = await _storage.readEntries();
    setState(() {
      _entriesWithImages = all.where((e) => e.imagePath != null).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_entriesWithImages.isEmpty) return const Center(child: Text('Tidak ada foto di galeri.'));

    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
      itemCount: _entriesWithImages.length,
      itemBuilder: (ctx, i) {
        final e = _entriesWithImages[i];
        return GestureDetector(
          onTap: () {
            showDialog(context: context, builder: (_) => Dialog(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Image.file(File(e.imagePath!)),
                Padding(padding: const EdgeInsets.all(8.0), child: Text(e.title)),
              ]),
            ));
          },
          child: Image.file(File(e.imagePath!), fit: BoxFit.cover),
        );
      },
    );
  }
}
