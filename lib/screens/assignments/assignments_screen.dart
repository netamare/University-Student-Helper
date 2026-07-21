import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../models/assignment_model.dart';
import '../../providers/assignment_provider.dart';
import '../../widgets/assignment_card.dart';

class AssignmentsScreen extends StatelessWidget {
  const AssignmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final assignments = context.watch<AssignmentProvider>().assignments;
    return Scaffold(
      appBar: AppBar(title: const Text('Assignment')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAssignmentForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Assignment'),
      ),
      body: assignments.isEmpty
          ? const Center(child: Text('No assignments yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              itemCount: assignments.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final assignment = assignments[index];
                return AssignmentCard(
                  assignment: assignment,
                  onTap: () =>
                      _showAssignmentForm(context, assignment: assignment),
                  onToggle: () => context
                      .read<AssignmentProvider>()
                      .toggleComplete(assignment),
                  onDelete: () => context
                      .read<AssignmentProvider>()
                      .deleteAssignment(assignment.id),
                );
              },
            ),
    );
  }

  Future<void> _showAssignmentForm(
    BuildContext context, {
    AssignmentModel? assignment,
  }) async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController(text: assignment?.title ?? '');
    final course = TextEditingController(text: assignment?.course ?? '');
    var dueDate =
        assignment?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    var priority = assignment?.priority ?? AssignmentPriority.medium;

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
                        assignment == null
                            ? 'Add Assignment'
                            : 'Edit Assignment',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: title,
                        decoration: const InputDecoration(labelText: 'Title'),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: course,
                        decoration: const InputDecoration(labelText: 'Course'),
                        validator: _required,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<AssignmentPriority>(
                        initialValue: priority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                        ),
                        items: AssignmentPriority.values
                            .map(
                              (item) => DropdownMenuItem(
                                value: item,
                                child: Text(item.name.toUpperCase()),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => priority = value ?? priority),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.event_outlined),
                        title: Text(
                          'Due ${dueDate.month}/${dueDate.day}/${dueDate.year}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final selected = await showDatePicker(
                            context: context,
                            initialDate: dueDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 365),
                            ),
                            lastDate: DateTime.now().add(
                              const Duration(days: 730),
                            ),
                          );
                          if (selected != null) {
                            setState(() => dueDate = selected);
                          }
                        },
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: () {
                          if (!formKey.currentState!.validate()) return;
                          final item = AssignmentModel(
                            id:
                                assignment?.id ??
                                DateTime.now().microsecondsSinceEpoch
                                    .toString(),
                            title: title.text.trim(),
                            course: course.text.trim(),
                            dueDate: dueDate,
                            priority: priority,
                            isComplete: assignment?.isComplete ?? false,
                          );
                          if (assignment == null) {
                            context.read<AssignmentProvider>().addAssignment(
                              item,
                            );
                          } else {
                            context.read<AssignmentProvider>().updateAssignment(
                              item,
                            );
                          }
                          Navigator.pop(sheetContext);
                        },
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save Assignment'),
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

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }
}
