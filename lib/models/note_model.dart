class NoteModel {
  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.lastEdited,
  });

  final String id;
  final String title;
  final String content;
  final DateTime lastEdited;

  String get preview {
    final clean = content.trim().replaceAll('\n', ' ');
    if (clean.length <= 90) return clean;
    return '${clean.substring(0, 90)}...';
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'content': content,
    'lastEdited': lastEdited.toIso8601String(),
  };

  factory NoteModel.fromMap(Map<dynamic, dynamic> map) {
    return NoteModel(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      lastEdited: DateTime.parse(map['lastEdited'] as String),
    );
  }
}
