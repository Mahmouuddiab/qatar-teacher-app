import 'package:qatar_teachers/core/params/change_password_params.dart';
import 'package:qatar_teachers/core/params/forgot_password_params.dart';
import 'package:qatar_teachers/core/params/login_params.dart';
import 'package:qatar_teachers/core/params/register_params.dart';
import 'package:qatar_teachers/core/params/verify_reset_otp_params.dart';
import 'package:qatar_teachers/features/auth/domain/entity/user_entity.dart';
import 'package:qatar_teachers/features/auth/domain/entity/verify_otp_result_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> register(RegisterParams registerParams);
  Future<UserEntity> login(LoginParams loginParams);
  Future<void> changePassword(ChangePasswordParams params);
  Future<void> logout();
  Future<String> forgotPassword(ForgotPasswordParams params);
  Future<VerifyOtpResultEntity> verifyResetOtp(VerifyResetOtpParams params);
}