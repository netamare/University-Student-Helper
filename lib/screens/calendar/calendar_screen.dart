import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../models/assignment_model.dart';
import '../../providers/assignment_provider.dart';
import '../../widgets/custom_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final assignments = context.watch<AssignmentProvider>().assignments;
    final selectedEvents = _eventsForDay(assignments, _selectedDay);

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          CustomCard(
            child: TableCalendar<AssignmentModel>(
              firstDay: DateTime.utc(2024),
              lastDay: DateTime.utc(2030),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
              eventLoader: (day) => _eventsForDay(assignments, day),
              calendarFormat: CalendarFormat.month,
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                });
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Events on ${AppDateUtils.readableDate(_selectedDay)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (selectedEvents.isEmpty)
            const Text('No assignments, exams, or course events for this day.')
          else
            ...selectedEvents.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: CustomCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.assignment_outlined),
                    title: Text(event.title),
                    subtitle: Text(event.course),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<AssignmentModel> _eventsForDay(
    List<AssignmentModel> assignments,
    DateTime day,
  ) {
    return assignments.where((assignment) {
      return isSameDay(assignment.dueDate, day);
    }).toList();
  }
}
