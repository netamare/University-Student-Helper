class ProfileModel {
  const ProfileModel({
    required this.fullName,
    required this.email,
    required this.university,
    required this.department,
    required this.studentId,
    required this.academicYear,
    required this.bio,
    this.photoPath,
  });

  final String fullName;
  final String email;
  final String university;
  final String department;
  final String studentId;
  final String academicYear;
  final String bio;
  final String? photoPath;

  static const empty = ProfileModel(
    fullName: 'Student Name',
    email: 'student@example.com',
    university: 'State University',
    department: 'Computer Science',
    studentId: 'STU-0001',
    academicYear: '3',
    bio: 'Focused student building strong study habits.',
  );

  ProfileModel copyWith({
    String? fullName,
    String? email,
    String? university,
    String? department,
    String? studentId,
    String? academicYear,
    String? bio,
    String? photoPath,
  }) {
    return ProfileModel(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      university: university ?? this.university,
      department: department ?? this.department,
      studentId: studentId ?? this.studentId,
      academicYear: academicYear ?? this.academicYear,
      bio: bio ?? this.bio,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  Map<String, dynamic> toMap() => {
    'fullName': fullName,
    'email': email,
    'university': university,
    'department': department,
    'studentId': studentId,
    'academicYear': academicYear,
    'bio': bio,
    'photoPath': photoPath,
  };

  factory ProfileModel.fromMap(Map<dynamic, dynamic> map) {
    return ProfileModel(
      fullName: map['fullName'] as String? ?? empty.fullName,
      email: map['email'] as String? ?? empty.email,
      university: map['university'] as String? ?? empty.university,
      department: map['department'] as String? ?? empty.department,
      studentId: map['studentId'] as String? ?? empty.studentId,
      academicYear: map['academicYear'] as String? ?? empty.academicYear,
      bio: map['bio'] as String? ?? empty.bio,
      photoPath: map['photoPath'] as String?,
    );
  }
}
