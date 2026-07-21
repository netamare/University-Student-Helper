import 'package:flutter/material.dart';

import '../core/utils/date_utils.dart';
import '../models/assignment_model.dart';
import 'custom_card.dart';

class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    super.key,
    required this.assignment,
    this.onTap,
    this.onToggle,
    this.onDelete,
  });

  final AssignmentModel assignment;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onDelete;

  Color _priorityColor(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return switch (assignment.priority) {
      AssignmentPriority.high => colors.error,
      AssignmentPriority.medium => colors.tertiary,
      AssignmentPriority.low => colors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final priorityColor = _priorityColor(context);
    final days = AppDateUtils.daysRemaining(assignment.dueDate);
    return CustomCard(
      onTap: onTap,
      child: Row(
        children: [
          Checkbox(
            value: assignment.isComplete,
            onChanged: (_) => onToggle?.call(),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: assignment.isComplete
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${assignment.course} • Due ${AppDateUtils.readableDate(assignment.dueDate)}',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(assignment.priority.name.toUpperCase()),
                      visualDensity: VisualDensity.compact,
                      side: BorderSide.none,
                      backgroundColor: priorityColor.withValues(alpha: 0.14),
                      labelStyle: TextStyle(
                        color: priorityColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Chip(
                      label: Text(days < 0 ? 'Overdue' : '$days days left'),
                      visualDensity: VisualDensity.compact,
                      side: BorderSide.none,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              tooltip: 'Delete assignment',
              icon: const Icon(Icons.delete_outline),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
