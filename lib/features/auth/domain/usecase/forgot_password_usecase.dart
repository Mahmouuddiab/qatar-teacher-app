import 'package:qatar_teachers/core/params/forgot_password_params.dart';
import 'package:qatar_teachers/features/auth/domain/repository/auth_repository.dart';

class ForgotPasswordUseCase {
  final AuthRepository _repository;
  ForgotPasswordUseCase(this._repository);

  Future<String> call(ForgotPasswordParams params) =>
      _repository.forgotPassword(params);
}