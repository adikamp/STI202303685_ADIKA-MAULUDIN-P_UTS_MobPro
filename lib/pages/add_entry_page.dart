import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:personal_journal/models/journal_entry.dart';
import 'package:personal_journal/services/storage_service.dart';

class AddEntryPage extends StatefulWidget {
  final JournalEntry? existing;
  final Function(JournalEntry) onSave;
  const AddEntryPage({this.existing, required this.onSave, Key? key}) : super(key: key);

  @override
  State<AddEntryPage> createState() => _AddEntryPageState();
}

class _AddEntryPageState extends State<AddEntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  DateTime _pickedDate = DateTime.now();
  File? _image;
  final _picker = ImagePicker();
  final _storage = StorageService();

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _titleCtrl.text = widget.existing!.title;
      _contentCtrl.text = widget.existing!.content;
      _pickedDate = widget.existing!.dateTime;
      if (widget.existing!.imagePath != null) _image = File(widget.existing!.imagePath!);
    }
  }

  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1024);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _pickDateTime() async {
    final DateTime? date = await showDatePicker(context: context, initialDate: _pickedDate, firstDate: DateTime(2000), lastDate: DateTime(2100));
    if (date == null) return;
    final TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_pickedDate));
    if (time == null) return;
    setState(() => _pickedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final id = widget.existing?.id ?? const Uuid().v4();
    String? storedImagePath = widget.existing?.imagePath;

    if (_image != null && (_image!.path != storedImagePath)) {
      final newName = 'img_$id${DateTime.now().millisecondsSinceEpoch}.jpg';
      storedImagePath = await _storage.saveImageFile(_image!, newName);
      // if editing and had old image, delete old
      if (widget.existing?.imagePath != null && widget.existing!.imagePath != storedImagePath) {
        await _storage.deleteImage(widget.existing!.imagePath!);
      }
    }

    final entry = JournalEntry(
      id: id,
      title: _titleCtrl.text.trim(),
      content: _contentCtrl.text.trim(),
      dateTime: _pickedDate,
      imagePath: storedImagePath,
    );

    widget.onSave(entry);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Catatan disimpan.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat.yMMMd().add_Hm().format(_pickedDate);
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Tambah Catatan' : 'Edit Catatan')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Judul'), validator: (v) => v == null || v.isEmpty ? 'Masukkan judul' : null),
                const SizedBox(height: 10),
                TextFormField(controller: _contentCtrl, maxLines: 6, decoration: const InputDecoration(labelText: 'Deskripsi / Catatan'), validator: (v) => v == null || v.isEmpty ? 'Masukkan catatan' : null),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(onPressed: _pickDateTime, icon: const Icon(Icons.calendar_today), label: Text(dateLabel)),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(onPressed: _pickImage, icon: const Icon(Icons.photo), label: const Text('Pilih Foto')),
                  ],
                ),
                const SizedBox(height: 12),
                if (_image != null) Image.file(_image!, height: 200, fit: BoxFit.cover),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: _save, child: const Text('Simpan')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
