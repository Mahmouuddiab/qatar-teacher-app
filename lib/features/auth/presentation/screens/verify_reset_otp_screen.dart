import 'dart:async';
// `hide TextDirection` avoids a clash with Flutter's TextDirection (intl exports one too)
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/localization/translation_keys.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:qatar_teachers/core/widgets/app_snackbar.dart';
import 'package:qatar_teachers/features/auth/presentation/providers/auth_providers.dart';

class VerifyResetOtpScreen extends ConsumerStatefulWidget {
  final String email;

  const VerifyResetOtpScreen({super.key, required this.email});

  @override
  ConsumerState<VerifyResetOtpScreen> createState() =>
      _VerifyResetOtpScreenState();
}

class _VerifyResetOtpScreenState extends ConsumerState<VerifyResetOtpScreen> {
  static const _codeLength = 6;
  static const _resendSeconds = 60;

  final _codeController = TextEditingController();
  final _focusNode = FocusNode();

  Timer? _timer;
  int _remaining = _resendSeconds;

  String get _code => _codeController.text;
  bool get _isComplete => _code.length == _codeLength;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() => setState(() {}));
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback(
          (_) => _focusNode.requestFocus(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ───────────── Actions ─────────────

  void _startTimer() {
    _timer?.cancel();
    setState(() => _remaining = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      if (_remaining <= 1) {
        timer.cancel();
        setState(() => _remaining = 0);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _onCodeChanged(String value) {
    setState(() {});
    if (value.length == _codeLength) _verify();
  }

  void _verify() {
    if (!_isComplete) return;
    FocusScope.of(context).unfocus();
    ref
        .read(verifyOtpProvider.notifier)
        .verify(email: widget.email, otp: _code);
  }

  void _clearCode() {
    _codeController.clear();
    setState(() {});
    _focusNode.requestFocus();
  }

  Future<void> _resend() async {
    await ref.read(forgotPasswordProvider.notifier).sendCode(widget.email);
    if (!mounted) return;
    _clearCode();
    _startTimer();
  }


  String get _formattedTime {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ───────────── Build ─────────────

  @override
  Widget build(BuildContext context) {
    // Verify result
    ref.listen<VerifyOtpState>(verifyOtpProvider, (prev, next) {
      if (next.status == VerifyOtpStatus.success && next.result != null) {
        // TODO: navigate to reset password screen with email + resetToken
        AppSnackBar.success(next.result!.message);
      } else if (next.status == VerifyOtpStatus.failure) {
        AppSnackBar.error(
          next.errorMessage ?? TranslationKeys.verifyOtp.invalidCode.tr(),
        );
        _clearCode();
      }
    });

    // Resend result
    ref.listen<ForgotPasswordState>(forgotPasswordProvider, (prev, next) {
      if (prev?.status != ForgotPasswordStatus.loading) return;
      if (next.status == ForgotPasswordStatus.success) {
        AppSnackBar.success(TranslationKeys.verifyOtp.newCodeSent.tr());
      } else if (next.status == ForgotPasswordStatus.failure) {
        AppSnackBar.error(
          next.errorMessage ?? TranslationKeys.verifyOtp.resendFailed.tr(),
        );
      }
    });

    final isVerifying = ref.watch(verifyOtpProvider.select((s) => s.isLoading));
    final isResending = ref.watch(
      forgotPasswordProvider.select((s) => s.isLoading),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: const BackButton(color: AppColors.primary),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ───── Header ─────
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                TranslationKeys.verifyOtp.title.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: '${TranslationKeys.verifyOtp.subtitle.tr()}\n',
                  children: [
                    TextSpan(
                      text: widget.email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                TranslationKeys.verifyOtp.expires.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
              const SizedBox(height: 50),

              // ───── Card: OTP + Verify ─────
              Container(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ───── Label + counter ─────
                    Row(
                      children: [
                        const Icon(
                          Icons.pin_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          TranslationKeys.verifyOtp.codeLabel.tr(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _isComplete
                                ? AppColors.primary
                                : AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_code.length}/$_codeLength',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _isComplete ? Colors.white : AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // ───── OTP boxes with one hidden TextField on top ─────
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => _focusNode.requestFocus(),
                      child: Stack(
                        children: [
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Row(
                              children: [
                                for (int index = 0; index < _codeLength; index++) ...[
                                  // dash between the two groups of 3
                                  if (index == _codeLength ~/ 2)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 6),
                                      child: Container(
                                        width: 10,
                                        height: 2,
                                        decoration: BoxDecoration(
                                          color: AppColors.border,
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                    )
                                  else if (index != 0)
                                    const SizedBox(width: 8),
                                  Expanded(
                                    child: Builder(
                                      builder: (_) {
                                        final isFilled = index < _code.length;
                                        final isActive = _focusNode.hasFocus &&
                                            (index == _code.length ||
                                                (index == _codeLength - 1 && _isComplete));

                                        return AnimatedContainer(
                                          duration: const Duration(milliseconds: 180),
                                          curve: Curves.easeOut,
                                          height: 58,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isFilled
                                                ? AppColors.primary.withValues(alpha: 0.06)
                                                : isActive
                                                ? Colors.white
                                                : AppColors.background,
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: isActive
                                                  ? AppColors.primary
                                                  : isFilled
                                                  ? AppColors.primary
                                                  .withValues(alpha: 0.35)
                                                  : AppColors.border,
                                              width: isActive ? 1.8 : 1.2,
                                            ),
                                            boxShadow: isActive
                                                ? [
                                              BoxShadow(
                                                color: AppColors.primary
                                                    .withValues(alpha: 0.15),
                                                blurRadius: 10,
                                                offset: const Offset(0, 3),
                                              ),
                                            ]
                                                : null,
                                          ),
                                          child: AnimatedSwitcher(
                                            duration: const Duration(milliseconds: 160),
                                            transitionBuilder: (child, anim) =>
                                                ScaleTransition(scale: anim, child: child),
                                            child: isFilled
                                                ? Text(
                                              _code[index],
                                              key: ValueKey('d$index${_code[index]}'),
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary,
                                              ),
                                            )
                                                : isActive
                                                ? Container(
                                              key: const ValueKey('cursor'),
                                              width: 2,
                                              height: 22,
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                BorderRadius.circular(2),
                                              ),
                                            )
                                                : const SizedBox.shrink(
                                              key: ValueKey('empty'),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0,
                              child: TextField(
                                controller: _codeController,
                                focusNode: _focusNode,
                                enabled: !isVerifying,
                                onChanged: _onCodeChanged,
                                maxLength: _codeLength,
                                keyboardType: TextInputType.number,
                                autofillHints: const [AutofillHints.oneTimeCode],
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                showCursor: false,
                                enableInteractiveSelection: false,
                                decoration: const InputDecoration(
                                  counterText: '',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // ───── Hint ─────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.content_paste_rounded,
                          size: 14,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          TranslationKeys.verifyOtp.pasteHint.tr(),
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // ───── Verify button ─────
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: (_isComplete && !isVerifying) ? _verify : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isVerifying
                            ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              TranslationKeys.verifyOtp.verifying.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                            : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              TranslationKeys.verifyOtp.verify.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.check_circle_outline_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ───── Resend ─────
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    TranslationKeys.verifyOtp.didntGetCode.tr(),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  if (isResending)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else if (_remaining > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        TranslationKeys.verifyOtp.resendIn.tr(
                          namedArgs: {'time': _formattedTime},
                        ),
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: _resend,
                      child: Text(
                        TranslationKeys.verifyOtp.resend.tr(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}