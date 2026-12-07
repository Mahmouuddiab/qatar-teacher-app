import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/localization/translation_keys.dart';
import 'package:qatar_teachers/core/params/change_password_params.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import '../providers/auth_providers.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  static const int _minPasswordLength = 8;

  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    ref
        .read(changePasswordProvider.notifier)
        .changePassword(
      ChangePasswordParams(
        currentPassword: _current.text,
        newPassword: _new.text,
      ),
    );
  }

  InputDecoration _decoration(
      String label, {
        required bool hidden,
        required VoidCallback onToggle,
      }) => InputDecoration(
    labelText: label,
    filled: true,
    fillColor: AppColors.surface,
    suffixIcon: IconButton(
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.textSecondary,
      ),
      onPressed: onToggle,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordProvider);

    ref.listen<ChangePasswordState>(changePasswordProvider, (prev, next) {
      if (next.status == ChangePasswordStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(TranslationKeys.changePassword.success.tr()),
          ),
        );
        Navigator.pop(context);
      } else if (next.status == ChangePasswordStatus.failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              next.errorMessage ?? TranslationKeys.changePassword.failed.tr(),
            ),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text(
          TranslationKeys.changePassword.title.tr(),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _current,
              obscureText: _hideCurrent,
              decoration: _decoration(
                TranslationKeys.changePassword.currentPassword.tr(),
                hidden: _hideCurrent,
                onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
              ),
              validator: (v) => (v == null || v.isEmpty)
                  ? TranslationKeys.changePassword.required.tr()
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _new,
              obscureText: _hideNew,
              decoration: _decoration(
                TranslationKeys.changePassword.newPassword.tr(),
                hidden: _hideNew,
                onToggle: () => setState(() => _hideNew = !_hideNew),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return TranslationKeys.changePassword.required.tr();
                }
                if (v.length < _minPasswordLength) {
                  return TranslationKeys.changePassword.minLength.tr(
                    namedArgs: {'count': _minPasswordLength.toString()},
                  );
                }
                if (v == _current.text) {
                  return TranslationKeys.changePassword.mustDiffer.tr();
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirm,
              obscureText: _hideConfirm,
              decoration: _decoration(
                TranslationKeys.changePassword.confirmPassword.tr(),
                hidden: _hideConfirm,
                onToggle: () => setState(() => _hideConfirm = !_hideConfirm),
              ),
              validator: (v) => v != _new.text
                  ? TranslationKeys.changePassword.noMatch.tr()
                  : null,
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: state.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: state.isLoading
                    ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(TranslationKeys.changePassword.update.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}