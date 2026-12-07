import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:qatar_teachers/core/localization/translation_keys.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';

class ForgotPasswordEmailField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onSubmitted;

  const ForgotPasswordEmailField({
    super.key,
    required this.controller,
    this.enabled = true,
    this.onSubmitted,
  });

  static final _emailRegex = RegExp(r'^[\w\.\-+]+@[\w\-]+\.[\w\.\-]+$');

  String? _validate(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return TranslationKeys.forgotPassword.valEmailRequired.tr();
    }
    if (!_emailRegex.hasMatch(email)) {
      return TranslationKeys.forgotPassword.valEmailInvalid.tr();
    }
    return null;
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TranslationKeys.forgotPassword.email.tr(),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          enabled: enabled,
          validator: _validate,
          onFieldSubmitted: onSubmitted,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          decoration: InputDecoration(
            hintText: 'example@email.com',
            hintStyle: TextStyle(color: Colors.grey.shade400),
            prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade500),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            border: _border(AppColors.border),
            enabledBorder: _border(AppColors.border),
            disabledBorder: _border(AppColors.border),
            focusedBorder: _border(AppColors.primary),
            errorBorder: _border(Colors.red.shade400),
            focusedErrorBorder: _border(Colors.red.shade400),
          ),
        ),
      ],
    );
  }
}