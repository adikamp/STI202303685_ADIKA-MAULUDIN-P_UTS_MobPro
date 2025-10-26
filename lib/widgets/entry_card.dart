import 'dart:io';
import 'package:flutter/material.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:intl/intl.dart';

class EntryCard extends StatelessWidget {
  final JournalEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EntryCard({required this.entry, required this.onEdit, required this.onDelete, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat.yMMMd().add_Hm().format(entry.dateTime);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      child: ListTile(
        leading: entry.imagePath != null
            ? Image.file(File(entry.imagePath!), width: 56, height: 56, fit: BoxFit.cover)
            : const Icon(Icons.note),
        title: Text(entry.title),
        subtitle: Text('$dateStr\n${entry.content}', maxLines: 2, overflow: TextOverflow.ellipsis),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') onEdit();
            if (v == 'delete') onDelete();
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'edit', child: Text('Edit')),
            const PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
