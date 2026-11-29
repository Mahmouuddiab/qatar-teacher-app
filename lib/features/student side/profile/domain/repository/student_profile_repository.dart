import 'package:qatar_teachers/core/params/update_profile_params.dart';
import '../entities/student_profile_entity.dart';

abstract class StudentProfileRepository {
  Future<StudentProfileEntity> getProfile();
  Future<void> updateProfile(UpdateProfileParams params);
  Future<void> logout();
}