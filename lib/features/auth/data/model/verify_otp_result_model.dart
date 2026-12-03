import 'package:qatar_teachers/features/auth/domain/entity/verify_otp_result_entity.dart';

class VerifyOtpResultModel extends VerifyOtpResultEntity {
  const VerifyOtpResultModel({
    required super.message,
    required super.resetToken,
    required super.expiresInSeconds,
  });

  factory VerifyOtpResultModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResultModel(
      message: json['message']?.toString() ?? 'Code verified.',
      resetToken: json['resetToken']?.toString() ?? '',
      expiresInSeconds: (json['expiresInSeconds'] as num?)?.toInt() ?? 600,
    );
  }
}