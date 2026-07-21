import 'package:flutter/material.dart';

import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/sign_in_screen.dart';
import '../screens/auth/sign_up_screen.dart';
import '../screens/calendar/calendar_screen.dart';
import '../screens/gpa/gpa_screen.dart';
import '../screens/settings/settings_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const forgotPassword = '/forgot-password';

  static const gpa = '/gpa';
  static const calendar = '/calendar';
  static const settings = '/settings';

  static Map<String, WidgetBuilder> routes = {
    signIn: (_) => const SignInScreen(),
    signUp: (_) => const SignUpScreen(),
    forgotPassword: (_) => const ForgotPasswordScreen(),

    gpa: (_) => const GpaScreen(),
    calendar: (_) => const CalendarScreen(),
    settings: (_) => const SettingsScreen(),
  };
}
