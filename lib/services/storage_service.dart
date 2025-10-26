import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:personal_journal/models/journal_entry.dart';

class StorageService {
  static const _fileName = 'journal_entries.json';

  Future<Directory> getAppDir() async {
    return await getApplicationDocumentsDirectory();
  }

  Future<File> _localFile() async {
    final dir = await getAppDir();
    return File('${dir.path}/$_fileName');
  }

  Future<List<JournalEntry>> readEntries() async {
    try {
      final file = await _localFile();
      if (!await file.exists()) return [];
      final contents = await file.readAsString();
      if (contents.isEmpty) return [];
      final List<dynamic> list = jsonDecode(contents);
      return list.map((e) => JournalEntry.fromMap(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> writeEntries(List<JournalEntry> entries) async {
    final file = await _localFile();
    final json = jsonEncode(entries.map((e) => e.toMap()).toList());
    await file.writeAsString(json);
  }

  Future<String> saveImageFile(File imageFile, String newName) async {
    final appDir = await getAppDir();
    final target = File('${appDir.path}/$newName');
    final saved = await imageFile.copy(target.path);
    return saved.path;
  }

  Future<void> deleteImage(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (e) {}
  }
}
