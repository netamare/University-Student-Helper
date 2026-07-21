import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  const HiveService._();

  static const coursesBox = 'courses';
  static const assignmentsBox = 'assignments';
  static const notesBox = 'notes';
  static const gradesBox = 'grades';
  static const gpaHistoryBox = 'gpa_history';
  static const settingsBox = 'settings';
  static const authBox = 'auth';
  static const profileBox = 'profile';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Future.wait([
      Hive.openBox(coursesBox),
      Hive.openBox(assignmentsBox),
      Hive.openBox(notesBox),
      Hive.openBox(gradesBox),
      Hive.openBox(gpaHistoryBox),
      Hive.openBox(settingsBox),
      Hive.openBox(authBox),
      Hive.openBox(profileBox),
    ]);
  }

  static Future<void> clearLocalData() async {
    await Future.wait([
      Hive.box(coursesBox).clear(),
      Hive.box(assignmentsBox).clear(),
      Hive.box(notesBox).clear(),
      Hive.box(gradesBox).clear(),
      Hive.box(gpaHistoryBox).clear(),
      Hive.box(profileBox).clear(),
    ]);
  }

  static Box box(String name) => Hive.box(name);
}
