enum AssignmentPriority { high, medium, low }

class AssignmentModel {
  AssignmentModel({
    required this.id,
    required this.title,
    required this.course,
    required this.dueDate,
    required this.priority,
    this.isComplete = false,
  });

  final String id;
  final String title;
  final String course;
  final DateTime dueDate;
  final AssignmentPriority priority;
  final bool isComplete;

  AssignmentModel copyWith({bool? isComplete}) {
    return AssignmentModel(
      id: id,
      title: title,
      course: course,
      dueDate: dueDate,
      priority: priority,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'course': course,
    'dueDate': dueDate.toIso8601String(),
    'priority': priority.name,
    'isComplete': isComplete,
  };

  factory AssignmentModel.fromMap(Map<dynamic, dynamic> map) {
    return AssignmentModel(
      id: map['id'] as String,
      title: map['title'] as String,
      course: map['course'] as String,
      dueDate: DateTime.parse(map['dueDate'] as String),
      priority: AssignmentPriority.values.byName(map['priority'] as String),
      isComplete: map['isComplete'] as bool? ?? false,
    );
  }
}
