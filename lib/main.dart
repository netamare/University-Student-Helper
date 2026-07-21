import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/assignment_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/gpa_provider.dart';
import 'providers/note_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';
import 'routes/app_routes.dart';
import 'screens/auth/auth_gate.dart';
import 'services/hive_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  await NotificationService.init();

  final settingsProvider = SettingsProvider();
  final authProvider = AuthProvider();
  final profileProvider = ProfileProvider();
  final courseProvider = CourseProvider();
  final assignmentProvider = AssignmentProvider();
  final noteProvider = NoteProvider();
  final gpaProvider = GpaProvider();

  await Future.wait([
    settingsProvider.load(),
    authProvider.load(),
    profileProvider.load(),
    courseProvider.loadCourses(),
    assignmentProvider.loadAssignments(),
    noteProvider.loadNotes(),
    gpaProvider.loadGpaData(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settingsProvider),
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: profileProvider),
        ChangeNotifierProvider.value(value: courseProvider),
        ChangeNotifierProvider.value(value: assignmentProvider),
        ChangeNotifierProvider.value(value: noteProvider),
        ChangeNotifierProvider.value(value: gpaProvider),
      ],
      child: const UniversityStudentHelperApp(),
    ),
  );
}

class UniversityStudentHelperApp extends StatelessWidget {
  const UniversityStudentHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routes: AppRoutes.routes,
      // AuthGate keeps the persisted session decision in one place.
      home: const AuthGate(),
    );
  }
}
