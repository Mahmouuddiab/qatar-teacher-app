class VerifyOtpResultEntity {
  final String message;
  final String resetToken;
  final int expiresInSeconds;

  const VerifyOtpResultEntity({
    required this.message,
    required this.resetToken,
    required this.expiresInSeconds,
  });
}