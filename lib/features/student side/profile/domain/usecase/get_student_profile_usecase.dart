import '../entities/student_profile_entity.dart';
import '../repository/student_profile_repository.dart';

class GetStudentProfileUseCase {
  final StudentProfileRepository _repository;
  const GetStudentProfileUseCase(this._repository);

  Future<StudentProfileEntity> call() => _repository.getProfile();
}