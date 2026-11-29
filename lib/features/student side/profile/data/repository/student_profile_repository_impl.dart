import 'package:qatar_teachers/core/error/app_exception.dart';
import 'package:qatar_teachers/core/error/failure.dart';
import 'package:qatar_teachers/core/params/update_profile_params.dart';
import '../../domain/entities/student_profile_entity.dart';
import '../../domain/repository/student_profile_repository.dart';
import '../data source/student_profile_ds.dart';

class StudentProfileRepositoryImpl implements StudentProfileRepository {
  final StudentProfileDs _remote;
  const StudentProfileRepositoryImpl(this._remote);

  @override
  Future<StudentProfileEntity> getProfile() async {
    try {
      return await _remote.getProfile();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Future<void> updateProfile(UpdateProfileParams params) async {
    try {
      return await _remote.updateProfile(params);
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }

  @override
  Future<void> logout() async {
    try {
      return await _remote.logout();
    } on ServerException catch (e) {
      throw ServerFailure(e.message);
    }
  }
}
