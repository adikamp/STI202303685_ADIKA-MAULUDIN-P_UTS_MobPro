import 'dart:convert';

class JournalEntry {
  String id;
  String title;
  String content;
  DateTime dateTime;
  String? imagePath;

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.dateTime,
    this.imagePath,
  });

  factory JournalEntry.fromMap(Map<String, dynamic> m) => JournalEntry(
        id: m['id'],
        title: m['title'],
        content: m['content'],
        dateTime: DateTime.parse(m['dateTime']),
        imagePath: m['imagePath'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'content': content,
        'dateTime': dateTime.toIso8601String(),
        'imagePath': imagePath,
      };

  String toJson() => jsonEncode(toMap());
}
