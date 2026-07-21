import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../providers/gpa_provider.dart';
import '../../widgets/custom_card.dart';

class GpaScreen extends StatefulWidget {
  const GpaScreen({super.key});

  @override
  State<GpaScreen> createState() => _GpaScreenState();
}

class _GpaScreenState extends State<GpaScreen> {
  final _course = TextEditingController();
  final _credits = TextEditingController(text: '3');
  String _grade = 'A';

  @override
  void dispose() {
    _course.dispose();
    _credits.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GpaProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('GPA Calculator')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          CustomCard(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: provider.currentGpa),
              duration: const Duration(milliseconds: 700),
              builder: (context, value, _) {
                return Column(
                  children: [
                    Text(
                      'Current Semester GPA',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      value.toStringAsFixed(2),
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          CustomCard(
            child: Column(
              children: [
                TextField(
                  controller: _course,
                  decoration: const InputDecoration(labelText: 'Course Name'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _credits,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Credit Hours',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _grade,
                        decoration: const InputDecoration(labelText: 'Grade'),
                        items: GpaProvider.gradePoints.keys
                            .map(
                              (grade) => DropdownMenuItem(
                                value: grade,
                                child: Text(grade),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _grade = value ?? _grade),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _addGrade,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Course'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: provider.grades.isEmpty
                            ? null
                            : provider.saveSemesterGpa,
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('Save GPA'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text('Courses', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...provider.grades.map(
            (grade) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CustomCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(grade.courseName),
                  subtitle: Text(
                    '${grade.creditHours} credits • ${grade.grade}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove course',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => provider.removeGrade(grade.id),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('GPA History', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ...provider.history.map(
            (record) => ListTile(
              leading: const Icon(Icons.history),
              title: Text(record.gpa.toStringAsFixed(2)),
              subtitle: Text(AppDateUtils.readableDate(record.createdAt)),
            ),
          ),
        ],
      ),
    );
  }

  void _addGrade() {
    final credits = int.tryParse(_credits.text.trim()) ?? 0;
    if (_course.text.trim().isEmpty || credits <= 0) return;
    context.read<GpaProvider>().addGrade(
      courseName: _course.text.trim(),
      creditHours: credits,
      grade: _grade,
    );
    _course.clear();
  }
}
