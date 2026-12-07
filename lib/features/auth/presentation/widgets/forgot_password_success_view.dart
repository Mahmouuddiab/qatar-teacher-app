import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/localization/translation_keys.dart';
import 'package:qatar_teachers/core/router/app_routes.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:qatar_teachers/features/auth/presentation/providers/auth_providers.dart';
import 'package:qatar_teachers/features/auth/presentation/widgets/auth_primary_button.dart';

class ForgotPasswordSuccessView extends ConsumerWidget {
  const ForgotPasswordSuccessView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(forgotPasswordProvider);
    final email = state.email ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const _SuccessIcon(),
        const SizedBox(height: 20),
        Text(
          TranslationKeys.forgotPassword.checkEmail.tr(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          state.message ?? TranslationKeys.forgotPassword.codeSentDefault.tr(),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 20),
        _EmailCard(
          email: email,
          onChange: state.isLoading
              ? null
              : () => ref.read(forgotPasswordProvider.notifier).reset(),
        ),
        const SizedBox(height: 28),
        AuthPrimaryButton(
          label: TranslationKeys.forgotPassword.enterCode.tr(),
          onPressed: () {
            // TODO: enable when the verify screen is ready:
            // Navigator.pushNamed(context, AppRoutes.verifyResetCode, arguments: email);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    TranslationKeys.forgotPassword.verifyComingSoon.tr(),
                  ),
                ),
              );
          },
        ),
        const SizedBox(height: 12),
        _ResendRow(
          isLoading: state.isLoading,
          onResend: () =>
              ref.read(forgotPasswordProvider.notifier).sendCode(email),
        ),
        TextButton(
          onPressed: () => Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.login,
                (_) => false,
          ),
          child: Text(
            TranslationKeys.forgotPassword.backToLogin.tr(),
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ),
      ],
    );
  }
}

class _SuccessIcon extends StatelessWidget {
  const _SuccessIcon();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 88,
        height: 88,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.mark_email_read_outlined,
          size: 44,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _EmailCard extends StatelessWidget {
  final String email;
  final VoidCallback? onChange;

  const _EmailCard({required this.email, this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Directional padding: flips automatically in Arabic (RTL)
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.email_outlined, color: Colors.grey.shade500),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              email,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          TextButton(
            onPressed: onChange,
            child: Text(
              TranslationKeys.forgotPassword.change.tr(),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onResend;

  const _ResendRow({required this.isLoading, required this.onResend});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          TranslationKeys.forgotPassword.didntGetCode.tr(),
          style: TextStyle(color: Colors.grey.shade600),
        ),
        TextButton(
          onPressed: isLoading ? null : onResend,
          child: isLoading
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : Text(
            TranslationKeys.forgotPassword.resend.tr(),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}