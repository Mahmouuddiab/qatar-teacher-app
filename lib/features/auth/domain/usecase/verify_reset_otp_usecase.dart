import 'package:qatar_teachers/core/params/verify_reset_otp_params.dart';
import 'package:qatar_teachers/features/auth/domain/entity/verify_otp_result_entity.dart';
import 'package:qatar_teachers/features/auth/domain/repository/auth_repository.dart';

class VerifyResetOtpUseCase {
  final AuthRepository _repository;
  VerifyResetOtpUseCase(this._repository);

  Future<VerifyOtpResultEntity> call(VerifyResetOtpParams params) =>
      _repository.verifyResetOtp(params);
}