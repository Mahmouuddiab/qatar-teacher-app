import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:qatar_teachers/core/error/app_exception.dart';
import 'package:qatar_teachers/core/network/api_constant.dart';
import 'package:qatar_teachers/core/network/dio_helper.dart';
import 'package:qatar_teachers/core/network/error_message.dart';
import 'package:qatar_teachers/core/params/update_profile_params.dart';
import '../models/student_profile_model.dart';

abstract class StudentProfileDs {
  Future<StudentProfileModel> getProfile();
  Future<void> updateProfile(UpdateProfileParams params);
  Future<void> logout();
}

class StudentProfileDsImpl implements StudentProfileDs {
  @override
  Future<StudentProfileModel> getProfile() async {
    try {
      final response = await DioHelper.get(
        path: ApiConstants.studentProfile,
        withAuth: true,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final json = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        return StudentProfileModel.fromJson(json);
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('student getProfile error: $e');
      throw ServerException();
    }
  }

  @override
  Future<void> updateProfile(UpdateProfileParams params) async {
    try {
      final response = await DioHelper.put(
        path: ApiConstants.updateStudentProfile,
        data: params.toJson(),
        withAuth: true,
      );

      if (response.statusCode == 200 || response.statusCode == 204) return;
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('student updateProfile error: $e');
      throw ServerException();
    }
  }

  @override
  Future<void> logout() async {
    try {
      final response = await DioHelper.post(
        path: ApiConstants.studentLogout,
        withAuth: true,
      );
      if (response.statusCode == 200 || response.statusCode == 204) return;
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('student logout error: $e');
      throw ServerException();
    }
  }
}
