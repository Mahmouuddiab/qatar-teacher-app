class StudentProfileEntity {
  final int id;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String role;
  final DateTime createdAt;

  const StudentProfileEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    required this.createdAt,
  });
}