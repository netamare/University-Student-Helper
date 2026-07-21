import 'package:flutter/material.dart';

import '../models/note_model.dart';
import '../services/hive_service.dart';

class NoteProvider extends ChangeNotifier {
  final List<NoteModel> _notes = [];
  String _query = '';

  List<NoteModel> get notes => List.unmodifiable(_notes);

  List<NoteModel> get filteredNotes {
    if (_query.trim().isEmpty) return notes;
    final q = _query.toLowerCase();
    return _notes.where((note) {
      return note.title.toLowerCase().contains(q) ||
          note.content.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> loadNotes() async {
    final box = HiveService.box(HiveService.notesBox);
    if (box.isEmpty) await _seed(box);
    _notes
      ..clear()
      ..addAll(box.values.map((item) => NoteModel.fromMap(item as Map)));
    _notes.sort((a, b) => b.lastEdited.compareTo(a.lastEdited));
    notifyListeners();
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> saveNote(NoteModel note) async {
    final index = _notes.indexWhere((item) => item.id == note.id);
    if (index == -1) {
      _notes.add(note);
    } else {
      _notes[index] = note;
    }
    _notes.sort((a, b) => b.lastEdited.compareTo(a.lastEdited));
    await HiveService.box(HiveService.notesBox).put(note.id, note.toMap());
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((item) => item.id == id);
    await HiveService.box(HiveService.notesBox).delete(id);
    notifyListeners();
  }

  Future<void> _seed(dynamic box) async {
    final samples = [
      NoteModel(
        id: 'note-1',
        title: 'Exam Prep Checklist',
        content:
            'Review lecture slides, summarize formulas, and solve two past papers before Friday.',
        lastEdited: DateTime.now().subtract(const Duration(hours: 4)),
      ),
      NoteModel(
        id: 'note-2',
        title: 'Project Ideas',
        content:
            'Build a study planner with course milestones, reminders, and team progress tracking.',
        lastEdited: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    for (final note in samples) {
      await box.put(note.id, note.toMap());
    }
  }
}
