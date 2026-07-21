class GradeModel {
  GradeModel({
    required this.id,
    required this.courseName,
    required this.creditHours,
    required this.grade,
    required this.points,
  });

  final String id;
  final String courseName;
  final int creditHours;
  final String grade;
  final double points;

  Map<String, dynamic> toMap() => {
    'id': id,
    'courseName': courseName,
    'creditHours': creditHours,
    'grade': grade,
    'points': points,
  };

  factory GradeModel.fromMap(Map<dynamic, dynamic> map) {
    return GradeModel(
      id: map['id'] as String,
      courseName: map['courseName'] as String,
      creditHours: map['creditHours'] as int,
      grade: map['grade'] as String,
      points: (map['points'] as num).toDouble(),
    );
  }
}

class GpaRecord {
  GpaRecord({required this.id, required this.gpa, required this.createdAt});

  final String id;
  final double gpa;
  final DateTime createdAt;

  Map<String, dynamic> toMap() => {
    'id': id,
    'gpa': gpa,
    'createdAt': createdAt.toIso8601String(),
  };

  factory GpaRecord.fromMap(Map<dynamic, dynamic> map) {
    return GpaRecord(
      id: map['id'] as String,
      gpa: (map['gpa'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
