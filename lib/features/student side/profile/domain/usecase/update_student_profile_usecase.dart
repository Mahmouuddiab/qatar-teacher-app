import 'package:qatar_teachers/core/params/update_profile_params.dart';
import '../repository/student_profile_repository.dart';

class UpdateStudentProfileUseCase {
  final StudentProfileRepository _repository;
  const UpdateStudentProfileUseCase(this._repository);

  Future<void> call(UpdateProfileParams params) =>
      _repository.updateProfile(params);
}