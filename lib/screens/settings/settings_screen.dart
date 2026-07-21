import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/settings_provider.dart';
import '../../services/hive_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  subtitle: Text(_themeLabel(settings.themeMode)),
                  onTap: () => _themeSheet(context, settings),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Language'),
                  subtitle: Text(
                    AppLocalizations.languageNames[settings
                            .locale
                            .languageCode] ??
                        'English',
                  ),
                  onTap: () => _languageSheet(context, settings),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Notifications', style: Theme.of(context).textTheme.titleMedium),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.class_outlined),
                  title: const Text('Upcoming classes'),
                  value: settings.classReminders,
                  onChanged: settings.setClassReminders,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.assignment_outlined),
                  title: const Text('Assignment deadlines'),
                  value: settings.assignmentReminders,
                  onChanged: settings.setAssignmentReminders,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.quiz_outlined),
                  title: const Text('Exams'),
                  value: settings.examReminders,
                  onChanged: settings.setExamReminders,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Daily study reminder'),
                  value: settings.dailyStudyReminders,
                  onChanged: settings.setDailyStudyReminders,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Data & information',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Card(
            child: Column(
              children: [
                _placeholder(
                  context,
                  Icons.backup_outlined,
                  'Backup & Restore',
                  'Local backup support is coming soon.',
                ),
                _placeholder(
                  context,
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  'Privacy policy placeholder.',
                ),
                _placeholder(
                  context,
                  Icons.description_outlined,
                  'Terms & Conditions',
                  'Terms and conditions placeholder.',
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('Clear Local Data'),
                  subtitle: const Text(
                    'Remove courses, assignments, notes, grades and profile',
                  ),
                  onTap: () => _clearData(context),
                ),
                const ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('App Version'),
                  trailing: Text('1.0.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Light Mode',
    ThemeMode.dark => 'Dark Mode',
    ThemeMode.system => 'System Default',
  };

  Widget _placeholder(
    BuildContext context,
    IconData icon,
    String title,
    String message,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message))),
  );

  void _themeSheet(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: ThemeMode.values
            .map(
              (mode) => RadioListTile<ThemeMode>(
                value: mode,
                groupValue: settings.themeMode,
                title: Text(_themeLabel(mode)),
                onChanged: (value) {
                  if (value != null) {
                    settings.setThemeMode(value);
                    Navigator.pop(sheet);
                  }
                },
              ),
            )
            .toList(),
      ),
    );
  }

  void _languageSheet(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: AppLocalizations.supportedLocales
              .map(
                (locale) => RadioListTile<String>(
                  value: locale.languageCode,
                  groupValue: settings.locale.languageCode,
                  title: Text(
                    AppLocalizations.languageNames[locale.languageCode]!,
                  ),
                  onChanged: (value) {
                    settings.setLocale(locale);
                    Navigator.pop(sheet);
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Future<void> _clearData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Clear local data?'),
        content: const Text(
          'This removes locally saved study data. Your sign-in state and preferences remain.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await HiveService.clearLocalData();
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Local data cleared. Restart the app to reload sample data.',
          ),
        ),
      );
  }
}
