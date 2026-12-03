class VerifyResetOtpParams {
  final String email;
  final String otp;

  const VerifyResetOtpParams({required this.email, required this.otp});

  Map<String, dynamic> toJson() => {'email': email.trim(), 'otp': otp.trim()};
}