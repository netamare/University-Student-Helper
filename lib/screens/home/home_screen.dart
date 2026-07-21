import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../models/course_model.dart';
import '../../models/note_model.dart';
import '../../providers/assignment_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/gpa_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/profile_provider.dart';
import '../../routes/app_routes.dart';
import '../../widgets/custom_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>().profile;
    final courseProvider = context.watch<CourseProvider>();
    final assignmentProvider = context.watch<AssignmentProvider>();
    final notes = context.watch<NoteProvider>().notes;
    final gpa = context.watch<GpaProvider>().currentGpa;
    final assignments = assignmentProvider.upcoming;
    final todayCourses = courseProvider.coursesForDay(_weekDay(_now));
    final completion = assignmentProvider.assignments.isEmpty
        ? 0.0
        : assignmentProvider.assignments
                  .where((item) => item.isComplete)
                  .length /
              assignmentProvider.assignments.length;
    final todayDue = assignments
        .where((item) => _sameDay(item.dueDate, _now))
        .length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.small(
        tooltip: 'AI study assistant',
        onPressed: () =>
            _snack('AI study assistant is ready for future integration.'),
        child: const Icon(Icons.auto_awesome),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 104),
          children: [
            _topBar(profile.fullName),
            const SizedBox(height: 16),
            TextField(
              readOnly: true,
              onTap: () =>
                  _snack('Search will cover courses, assignments and notes.'),
              decoration: const InputDecoration(
                hintText: 'Search your study space',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 18),
            _welcome(
              profile.fullName,
              profile.university,
              profile.department,
              gpa,
              completion,
            ),
            const SizedBox(height: 16),
            _focus(todayCourses.length, todayDue, completion),
            const SizedBox(height: 20),
            _heading('Quick actions', Icons.bolt_outlined),
            const SizedBox(height: 10),
            _quickActions(),
            const SizedBox(height: 20),
            _heading("Today's classes", Icons.class_outlined),
            const SizedBox(height: 10),
            _classes(todayCourses),
            const SizedBox(height: 20),
            _heading('Upcoming assignments', Icons.assignment_late_outlined),
            const SizedBox(height: 10),
            _assignments(assignments),
            const SizedBox(height: 20),
            _studyProgress(completion),
            const SizedBox(height: 20),
            _heading('Your statistics', Icons.bar_chart_outlined),
            const SizedBox(height: 10),
            _stats(
              courseProvider.courses.length,
              assignmentProvider.assignments.length,
              notes.length,
              gpa,
            ),
            const SizedBox(height: 20),
            _heading('Recent notes', Icons.sticky_note_2_outlined),
            const SizedBox(height: 10),
            _notes(notes),
            const SizedBox(height: 20),
            _calendar(assignments),
            const SizedBox(height: 20),
            _achievements(),
            const SizedBox(height: 20),
            _quote(),
          ],
        ),
      ),
    );
  }

  Widget _topBar(String name) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _greeting(),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(_dateText(), style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
      IconButton(
        onPressed: () => _snack('No new smart reminders.'),
        icon: const Icon(Icons.notifications_none_rounded),
      ),
      CircleAvatar(child: Text(name.isEmpty ? 'S' : name[0].toUpperCase())),
    ],
  );

  Widget _welcome(
    String name,
    String university,
    String department,
    double gpa,
    double progress,
  ) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [c.primary, c.tertiary]),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, $name',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: c.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '$department • $university',
            style: TextStyle(color: c.onPrimary.withValues(alpha: .85)),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _heroMetric('GPA', gpa.toStringAsFixed(2), c),
              _heroMetric('Progress', '${(progress * 100).round()}%', c),
              _heroMetric('Semester', '54 days', c),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroMetric(String label, String value, ColorScheme c) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: c.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(label, style: TextStyle(color: c.onPrimary.withValues(alpha: .8))),
      ],
    ),
  );

  Widget _focus(int classes, int due, double progress) => Row(
    children: [
      Expanded(
        child: _focusTile('Classes', '$classes today', Icons.class_outlined),
      ),
      const SizedBox(width: 10),
      Expanded(child: _focusTile('Due', '$due today', Icons.timer_outlined)),
      const SizedBox(width: 10),
      Expanded(
        child: _focusTile(
          'Streak',
          '7 days',
          Icons.local_fire_department_outlined,
        ),
      ),
    ],
  );

  Widget _focusTile(String title, String value, IconData icon) {
    final c = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c.onSecondaryContainer),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(title, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  Widget _heading(String title, IconData icon) => Row(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 8),
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
    ],
  );

  Widget _quickActions() {
    const actions = [
      (Icons.add_circle_outline, 'Course'),
      (Icons.assignment_add, 'Assignment'),
      (Icons.note_add_outlined, 'Note'),
      (Icons.calculate_outlined, 'GPA'),
      (Icons.calendar_today_outlined, 'Calendar'),
      (Icons.timer_outlined, 'Timer'),
    ];
    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final action = actions[i];
          return InkWell(
            onTap: () => _action(action.$2),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 82,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(action.$1, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 6),
                  Text(
                    action.$2,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _classes(List<CourseModel> courses) => CustomCard(
    child: courses.isEmpty
        ? const Text('No classes scheduled for today. Enjoy the extra time!')
        : Column(
            children: courses
                .map<Widget>(
                  (course) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.school_outlined,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(course.name),
                    subtitle: Text(
                      '${course.startTime} - ${course.endTime} • ${course.room}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                )
                .toList(),
          ),
  );

  Widget _assignments(List<AssignmentModel> assignments) => CustomCard(
    child: assignments.isEmpty
        ? const Text('No upcoming assignments.')
        : Column(
            children: assignments
                .take(3)
                .map<Widget>(
                  (assignment) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.assignment_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(assignment.title),
                    subtitle: Text(assignment.course),
                    trailing: Text(
                      _countdown(assignment.dueDate),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
  );

  Widget _studyProgress(double progress) => CustomCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Weekly study progress',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            Text(
              '${(progress * 100).round()}%',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: progress,
          minHeight: 12,
          borderRadius: BorderRadius.circular(12),
        ),
        const SizedBox(height: 8),
        const Text('Productivity score • Keep building your streak!'),
      ],
    ),
  );

  Widget _stats(int courses, int assignments, int notes, double gpa) =>
      GridView.count(
        crossAxisCount: MediaQuery.sizeOf(context).width > 650 ? 3 : 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.55,
        children: [
          _stat('Courses', '$courses', Icons.school_outlined),
          _stat('Assignments', '$assignments', Icons.assignment_outlined),
          _stat('Notes', '$notes', Icons.note_outlined),
          _stat('GPA', gpa.toStringAsFixed(2), Icons.trending_up_outlined),
          _stat('Attendance', '92%', Icons.fact_check_outlined),
          _stat('Streak', '7 days', Icons.local_fire_department_outlined),
        ],
      );
  Widget _stat(String label, String value, IconData icon) => CustomCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
  Widget _notes(List<NoteModel> notes) => CustomCard(
    child: notes.isEmpty
        ? const Text('Capture an idea to see it here.')
        : Column(
            children: notes
                .take(2)
                .map<Widget>(
                  (note) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.sticky_note_2_outlined),
                    title: Text(note.title),
                    subtitle: Text(
                      note.preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
          ),
  );
  Widget _calendar(List<AssignmentModel> assignments) => CustomCard(
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text('${_now.day}')),
      title: const Text('Calendar preview'),
      subtitle: Text(
        assignments.isEmpty
            ? 'Nothing urgent today.'
            : '${assignments.length} upcoming deadlines',
      ),
      trailing: IconButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.calendar),
        icon: const Icon(Icons.arrow_forward),
      ),
    ),
  );
  Widget _achievements() => CustomCard(
    child: Row(
      children: [
        _badge(Icons.local_fire_department_outlined, '7-day streak'),
        _badge(Icons.task_alt_outlined, 'Focused'),
        _badge(Icons.auto_graph_outlined, 'On track'),
      ],
    ),
  );
  Widget _badge(IconData icon, String text) => Expanded(
    child: Column(
      children: [
        CircleAvatar(child: Icon(icon)),
        const SizedBox(height: 8),
        Text(text, style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
  Widget _quote() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.inverseSurface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      '“Small progress every day adds up to remarkable results.”',
      style: TextStyle(
        color: Theme.of(context).colorScheme.onInverseSurface,
        fontStyle: FontStyle.italic,
      ),
    ),
  );
  void _action(String action) {
    if (action == 'GPA')
      Navigator.pushNamed(context, AppRoutes.gpa);
    else if (action == 'Calendar')
      Navigator.pushNamed(context, AppRoutes.calendar);
    else
      _snack('$action can be added from its dedicated tab.');
  }

  void _snack(String value) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(value)));
  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
  String _countdown(DateTime date) {
    final days = date
        .difference(DateTime(_now.year, _now.month, _now.day))
        .inDays;
    return days < 0
        ? 'Overdue'
        : days == 0
        ? 'Due today'
        : '${days}d left';
  }

  String _greeting() => _now.hour < 12
      ? 'Good morning'
      : _now.hour < 18
      ? 'Good afternoon'
      : 'Good evening';
  String _dateText() =>
      '${_now.year}-${_now.month.toString().padLeft(2, '0')}-${_now.day.toString().padLeft(2, '0')} • ${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';
  String _weekDay(DateTime day) => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ][day.weekday - 1];
}
