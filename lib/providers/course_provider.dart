import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../services/hive_service.dart';

class CourseProvider extends ChangeNotifier {
  final List<CourseModel> _courses = [];

  List<CourseModel> get courses => List.unmodifiable(_courses);

  Future<void> loadCourses() async {
    final box = HiveService.box(HiveService.coursesBox);
    if (box.isEmpty) await _seed(box);
    _courses
      ..clear()
      ..addAll(box.values.map((item) => CourseModel.fromMap(item as Map)));
    notifyListeners();
  }

  List<CourseModel> coursesForDay(String day) {
    return _courses.where((course) => course.day == day).toList();
  }

  Future<void> addCourse(CourseModel course) async {
    _courses.add(course);
    await HiveService.box(
      HiveService.coursesBox,
    ).put(course.id, course.toMap());
    notifyListeners();
  }

  Future<void> _seed(dynamic box) async {
    final samples = [
      CourseModel(
        id: 'course-1',
        name: 'Data Structures',
        instructor: 'Dr. Maya Chen',
        room: 'ENG 204',
        day: 'Monday',
        startTime: '09:00',
        endTime: '10:30',
      ),
      CourseModel(
        id: 'course-2',
        name: 'Linear Algebra',
        instructor: 'Prof. James Patel',
        room: 'SCI 112',
        day: 'Wednesday',
        startTime: '11:00',
        endTime: '12:30',
      ),
      CourseModel(
        id: 'course-3',
        name: 'Academic Writing',
        instructor: 'Dr. Sofia Adams',
        room: 'ART 301',
        day: 'Friday',
        startTime: '14:00',
        endTime: '15:30',
      ),
    ];

    for (final course in samples) {
      await box.put(course.id, course.toMap());
    }
  }
}
