import 'package:qatar_teachers/core/params/change_password_params.dart';
import 'package:qatar_teachers/core/params/forgot_password_params.dart';
import 'package:qatar_teachers/core/params/login_params.dart';
import 'package:qatar_teachers/core/params/register_params.dart';
import 'package:qatar_teachers/core/params/verify_reset_otp_params.dart';
import 'package:qatar_teachers/features/auth/data/data%20source/auth_remote_ds.dart';
import 'package:qatar_teachers/features/auth/domain/entity/user_entity.dart';
import 'package:qatar_teachers/features/auth/domain/entity/verify_otp_result_entity.dart';
import 'package:qatar_teachers/features/auth/domain/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDs _remote;
  AuthRepositoryImpl(this._remote);
  @override
  Future<UserEntity> login(LoginParams loginParams) async {
    return await _remote.login(loginParams);
  }

  @override
  Future<UserEntity> register(RegisterParams registerParams) async {
    return await _remote.register(registerParams);
  }

  @override
  Future<void> changePassword(ChangePasswordParams params) async {
    return await _remote.changePassword(params);
  }

  @override
  Future<void> logout() async {
    return await _remote.logout();
  }

  @override
  Future<String> forgotPassword(ForgotPasswordParams params) =>
      _remote.forgotPassword(params);

  @override
  Future<VerifyOtpResultEntity> verifyResetOtp(VerifyResetOtpParams params) =>
      _remote.verifyResetOtp(params);
}
