import '../../domain/entities/student_profile_entity.dart';

class StudentProfileModel extends StudentProfileEntity {
  const StudentProfileModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.phoneNumber,
    required super.role,
    required super.createdAt,
  });

  factory StudentProfileModel.fromJson(Map<String, dynamic> json) {
    // The API nests the data: { "user": {...}, "teacherProfile": null }
    final user = (json['user'] ?? json) as Map<String, dynamic>;

    return StudentProfileModel(
      id: (user['id'] ?? 0) as int,
      fullName: (user['fullName'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      phoneNumber: (user['phoneNumber'] ?? '').toString(),
      role: (user['role'] ?? '').toString(),
      createdAt: DateTime.tryParse((user['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}