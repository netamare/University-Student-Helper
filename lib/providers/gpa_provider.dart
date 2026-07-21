import 'package:flutter/material.dart';

import '../models/grade_model.dart';
import '../services/hive_service.dart';

class GpaProvider extends ChangeNotifier {
  static const gradePoints = {
    'A': 4.0,
    'A-': 3.75,
    'B+': 3.5,
    'B': 3.0,
    'B-': 2.75,
    'C+': 2.5,
    'C': 2.0,
    'D': 1.0,
    'F': 0.0,
  };

  final List<GradeModel> _grades = [];
  final List<GpaRecord> _history = [];

  List<GradeModel> get grades => List.unmodifiable(_grades);
  List<GpaRecord> get history => List.unmodifiable(_history);

  double get currentGpa {
    final credits = _grades.fold<int>(
      0,
      (sum, grade) => sum + grade.creditHours,
    );
    if (credits == 0) return 0;
    final weighted = _grades.fold<double>(
      0,
      (sum, grade) => sum + grade.creditHours * grade.points,
    );
    return weighted / credits;
  }

  Future<void> loadGpaData() async {
    final gradesBox = HiveService.box(HiveService.gradesBox);
    final historyBox = HiveService.box(HiveService.gpaHistoryBox);
    if (gradesBox.isEmpty) await _seed(gradesBox, historyBox);
    _grades
      ..clear()
      ..addAll(gradesBox.values.map((item) => GradeModel.fromMap(item as Map)));
    _history
      ..clear()
      ..addAll(historyBox.values.map((item) => GpaRecord.fromMap(item as Map)));
    _history.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  Future<void> addGrade({
    required String courseName,
    required int creditHours,
    required String grade,
  }) async {
    final item = GradeModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      courseName: courseName,
      creditHours: creditHours,
      grade: grade,
      points: gradePoints[grade] ?? 0,
    );
    _grades.add(item);
    await HiveService.box(HiveService.gradesBox).put(item.id, item.toMap());
    notifyListeners();
  }

  Future<void> removeGrade(String id) async {
    _grades.removeWhere((item) => item.id == id);
    await HiveService.box(HiveService.gradesBox).delete(id);
    notifyListeners();
  }

  Future<void> saveSemesterGpa() async {
    final record = GpaRecord(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      gpa: currentGpa,
      createdAt: DateTime.now(),
    );
    _history.insert(0, record);
    await HiveService.box(
      HiveService.gpaHistoryBox,
    ).put(record.id, record.toMap());
    notifyListeners();
  }

  Future<void> _seed(dynamic gradesBox, dynamic historyBox) async {
    final samples = [
      GradeModel(
        id: 'grade-1',
        courseName: 'Data Structures',
        creditHours: 3,
        grade: 'A-',
        points: gradePoints['A-']!,
      ),
      GradeModel(
        id: 'grade-2',
        courseName: 'Linear Algebra',
        creditHours: 4,
        grade: 'B+',
        points: gradePoints['B+']!,
      ),
    ];
    for (final grade in samples) {
      await gradesBox.put(grade.id, grade.toMap());
    }
    final record = GpaRecord(
      id: 'gpa-1',
      gpa: 3.61,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    );
    await historyBox.put(record.id, record.toMap());
  }
}
