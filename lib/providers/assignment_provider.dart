import 'package:flutter/material.dart';

import '../models/assignment_model.dart';
import '../services/hive_service.dart';
import '../services/notification_service.dart';

class AssignmentProvider extends ChangeNotifier {
  final List<AssignmentModel> _assignments = [];

  List<AssignmentModel> get assignments => List.unmodifiable(_assignments);

  List<AssignmentModel> get upcoming {
    final items = _assignments.where((item) => !item.isComplete).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return items;
  }

  Future<void> loadAssignments() async {
    final box = HiveService.box(HiveService.assignmentsBox);
    if (box.isEmpty) await _seed(box);
    _assignments
      ..clear()
      ..addAll(box.values.map((item) => AssignmentModel.fromMap(item as Map)));
    notifyListeners();
  }

  Future<void> addAssignment(
    AssignmentModel assignment, {
    bool notify = true,
  }) async {
    _assignments.add(assignment);
    await HiveService.box(
      HiveService.assignmentsBox,
    ).put(assignment.id, assignment.toMap());
    if (notify) {
      await NotificationService.showAssignmentReminder(
        id: assignment.id.hashCode,
        title: 'Assignment added',
        body: '${assignment.title} is due soon.',
      );
    }
    notifyListeners();
  }

  Future<void> updateAssignment(AssignmentModel assignment) async {
    final index = _assignments.indexWhere((item) => item.id == assignment.id);
    if (index == -1) return;
    _assignments[index] = assignment;
    await HiveService.box(
      HiveService.assignmentsBox,
    ).put(assignment.id, assignment.toMap());
    notifyListeners();
  }

  Future<void> deleteAssignment(String id) async {
    _assignments.removeWhere((item) => item.id == id);
    await HiveService.box(HiveService.assignmentsBox).delete(id);
    notifyListeners();
  }

  Future<void> toggleComplete(AssignmentModel assignment) async {
    await updateAssignment(
      assignment.copyWith(isComplete: !assignment.isComplete),
    );
  }

  Future<void> _seed(dynamic box) async {
    final samples = [
      AssignmentModel(
        id: 'assignment-1',
        title: 'Algorithm Analysis Report',
        course: 'Data Structures',
        dueDate: DateTime.now().add(const Duration(days: 3)),
        priority: AssignmentPriority.high,
      ),
      AssignmentModel(
        id: 'assignment-2',
        title: 'Matrix Problem Set',
        course: 'Linear Algebra',
        dueDate: DateTime.now().add(const Duration(days: 6)),
        priority: AssignmentPriority.medium,
      ),
      AssignmentModel(
        id: 'assignment-3',
        title: 'Research Reflection',
        course: 'Academic Writing',
        dueDate: DateTime.now().add(const Duration(days: 10)),
        priority: AssignmentPriority.low,
      ),
    ];

    for (final assignment in samples) {
      await box.put(assignment.id, assignment.toMap());
    }
  }
}
