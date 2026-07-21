import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/course_model.dart';
import '../../providers/course_provider.dart';
import '../../widgets/course_card.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Schedule'),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCourseForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Course'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.defaultPadding,
          AppConstants.defaultPadding,
          AppConstants.defaultPadding,
          128,
        ),
        itemCount: AppConstants.weekdays.length,
        separatorBuilder: (_, _) => const SizedBox(height: 28),
        itemBuilder: (context, index) {
          final day = AppConstants.weekdays[index];
          final dayCourses = provider.coursesForDay(day);
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: Duration(milliseconds: 260 + (index * 70)),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) => Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 18 * (1 - value)),
                child: child,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 5,
                      height: 28,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      day,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (dayCourses.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_available_outlined,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'No classes scheduled',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  )
                else
                  ...dayCourses.map(
                    (course) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CourseCard(course: course),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCourseForm(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final instructor = TextEditingController();
    final room = TextEditingController();
    final start = TextEditingController(text: '09:00');
    final end = TextEditingController(text: '10:30');
    var day = AppConstants.weekdays.first;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Add Course',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      _field(name, 'Course Name'),
                      _field(instructor, 'Instructor'),
                      _field(room, 'Room'),
                      DropdownButtonFormField<String>(
                        initialValue: day,
                        decoration: const InputDecoration(labelText: 'Day'),
                        items: AppConstants.weekdays
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => day = value ?? day),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _field(start, 'Start Time')),
                          const SizedBox(width: 12),
                          Expanded(child: _field(end, 'End Time')),
                        ],
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          context.read<CourseProvider>().addCourse(
                            CourseModel(
                              id: DateTime.now().microsecondsSinceEpoch
                                  .toString(),
                              name: name.text.trim(),
                              instructor: instructor.text.trim(),
                              room: room.text.trim(),
                              day: day,
                              startTime: start.text.trim(),
                              endTime: end.text.trim(),
                            ),
                          );
                          Navigator.pop(sheetContext);
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Course'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      ),
    );
  }
}
