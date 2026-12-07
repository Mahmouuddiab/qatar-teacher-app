/// Translation keys for the application.
///
/// Usage:
/// ```dart
/// Text(TranslationKeys.register.title.tr())
/// ```
class TranslationKeys {
  TranslationKeys._();

  static const Register register = Register();
  static const Login login = Login();
  static const Language language = Language();
  static const ForgotPassword forgotPassword = ForgotPassword();
  static const VerifyOtp verifyOtp = VerifyOtp();
  static const ChangePassword changePassword = ChangePassword();
}

class ChangePassword {
  const ChangePassword();

  final String title = 'change_password.title';
  final String currentPassword = 'change_password.current_password';
  final String newPassword = 'change_password.new_password';
  final String confirmPassword = 'change_password.confirm_password';
  final String update = 'change_password.update';
  final String required = 'change_password.required';
  final String minLength = 'change_password.min_length';
  final String mustDiffer = 'change_password.must_differ';
  final String noMatch = 'change_password.no_match';
  final String success = 'change_password.success';
  final String failed = 'change_password.failed';
}

class VerifyOtp {
  const VerifyOtp();

  final String title = 'verify_otp.title';
  final String subtitle = 'verify_otp.subtitle';
  final String expires = 'verify_otp.expires';
  final String codeLabel = 'verify_otp.code_label';
  final String pasteHint = 'verify_otp.paste_hint';
  final String verifying = 'verify_otp.verifying';
  final String verify = 'verify_otp.verify';
  final String didntGetCode = 'verify_otp.didnt_get_code';
  final String resendIn = 'verify_otp.resend_in';
  final String resend = 'verify_otp.resend';
  final String invalidCode = 'verify_otp.invalid_code';
  final String newCodeSent = 'verify_otp.new_code_sent';
  final String resendFailed = 'verify_otp.resend_failed';
}

class ForgotPassword {
  const ForgotPassword();

  final String codeSent = 'forgot_password.code_sent';
  final String checkEmail = 'forgot_password.check_email';
  final String codeSentDefault = 'forgot_password.code_sent_default';
  final String enterCode = 'forgot_password.enter_code';
  final String verifyComingSoon = 'forgot_password.verify_coming_soon';
  final String backToLogin = 'forgot_password.back_to_login';
  final String change = 'forgot_password.change';
  final String didntGetCode = 'forgot_password.didnt_get_code';
  final String resend = 'forgot_password.resend';
  final String title = 'forgot_password.title';
  final String subtitle = 'forgot_password.subtitle';
  final String email = 'forgot_password.email';
  final String valEmailRequired = 'forgot_password.val_email_required';
  final String valEmailInvalid = 'forgot_password.val_email_invalid';
  final String sendCode = 'forgot_password.send_code';
}

class Language {
  const Language();

  final String title = 'language.title';
  final String english = 'language.english';
  final String arabic = 'language.arabic';
}

class Login {
  const Login();

  final String title = 'login.title';
  final String subtitle = 'login.subtitle';
  final String email = 'login.email';
  final String emailHint = 'login.email_hint';
  final String password = 'login.password';
  final String passwordHint = 'login.password_hint';
  final String forgotPassword = 'login.forgot_password';
  final String logIn = 'login.log_in';
  final String noAccount = 'login.no_account';
  final String register = 'login.register';
  final String loginSuccess = 'login.login_success';
  final String valEmailRequired = 'login.val_email_required';
  final String valPasswordRequired = 'login.val_password_required';
}

class Register {
  const Register();

  final String title = 'register.title';
  final String subtitle = 'register.subtitle';
  final String student = 'register.student';
  final String teacher = 'register.teacher';
  final String fullName = 'register.full_name';
  final String fullNameHint = 'register.full_name_hint';
  final String email = 'register.email';
  final String emailHint = 'register.email_hint';
  final String phone = 'register.phone';
  final String password = 'register.password';
  final String passwordHint = 'register.password_hint';
  final String agreePrefix = 'register.agree_prefix';
  final String terms = 'register.terms';
  final String and = 'register.and';
  final String privacy = 'register.privacy';
  final String createAccount = 'register.create_account';
  final String haveAccount = 'register.have_account';
  final String logIn = 'register.log_in';
  final String agreeWarning = 'register.agree_warning';
  final String accountCreated = 'register.account_created';
  final String valNameRequired = 'register.val_name_required';
  final String valEmailRequired = 'register.val_email_required';
  final String valPhoneRequired = 'register.val_phone_required';
  final String valPasswordRequired = 'register.val_password_required';
}