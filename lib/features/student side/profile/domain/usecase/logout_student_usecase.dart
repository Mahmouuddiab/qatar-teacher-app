import '../repository/student_profile_repository.dart';

class LogoutStudentUseCase {
  final StudentProfileRepository _repository;
  const LogoutStudentUseCase(this._repository);

  Future<void> call() => _repository.logout();
}