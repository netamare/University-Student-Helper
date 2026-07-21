class CourseModel {
  CourseModel({
    required this.id,
    required this.name,
    required this.instructor,
    required this.room,
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  final String id;
  final String name;
  final String instructor;
  final String room;
  final String day;
  final String startTime;
  final String endTime;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'instructor': instructor,
    'room': room,
    'day': day,
    'startTime': startTime,
    'endTime': endTime,
  };

  factory CourseModel.fromMap(Map<dynamic, dynamic> map) {
    return CourseModel(
      id: map['id'] as String,
      name: map['name'] as String,
      instructor: map['instructor'] as String,
      room: map['room'] as String,
      day: map['day'] as String,
      startTime: map['startTime'] as String,
      endTime: map['endTime'] as String,
    );
  }
}
