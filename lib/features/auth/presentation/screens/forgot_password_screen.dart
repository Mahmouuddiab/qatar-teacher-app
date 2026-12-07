import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/localization/translation_keys.dart';
import 'package:qatar_teachers/core/router/app_routes.dart';
import 'package:qatar_teachers/core/widgets/app_snackbar.dart';
import 'package:qatar_teachers/features/auth/presentation/providers/auth_providers.dart';
import '../../../../core/utils/app_colors.dart';
import '../widgets/forgot_password_form.dart';
import '../widgets/forgot_password_header.dart';

class ForgotPasswordScreen extends ConsumerWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<ForgotPasswordState>(forgotPasswordProvider, (prev, next) {
      // Only react while this screen is on top. The verify screen
      // uses the same provider for resend and shows its own messages.
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;

      final wasLoading = prev?.status == ForgotPasswordStatus.loading;

      if (next.status == ForgotPasswordStatus.failure &&
          next.errorMessage != null) {
        AppSnackBar.error(next.errorMessage!);
      } else if (wasLoading &&
          next.status == ForgotPasswordStatus.success &&
          next.email != null) {
        AppSnackBar.success(
          next.message ?? TranslationKeys.forgotPassword.codeSent.tr(),
        );
        Navigator.pushNamed(
          context,
          AppRoutes.verifyResetOtp,
          arguments: next.email,
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: const BackButton(color: AppColors.primary),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ForgotPasswordHeader(),
              SizedBox(height: 28),
              ForgotPasswordForm(),
            ],
          ),
        ),
      ),
    );
  }
}