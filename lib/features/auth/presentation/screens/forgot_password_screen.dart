import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/finance_api_service.dart';
import '../../../../core/theme/app_colors.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    this.initialEmail = '',
  });

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  static const int _resendCooldownSeconds = 60;

  final _requestFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _codeSent = false;
  int _expiresInMinutes = 15;
  int _resendSecondsRemaining = 0;
  Timer? _resendTimer;

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final trimmed = widget.initialEmail.trim();
    if (trimmed.isNotEmpty) {
      _emailController.text = trimmed;
    }
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSecondsRemaining = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSecondsRemaining <= 1) {
        timer.cancel();
        setState(() => _resendSecondsRemaining = 0);
      } else {
        setState(() => _resendSecondsRemaining -= 1);
      }
    });
  }

  void _goBackToLogin({String? prefillEmail}) {
    final email = (prefillEmail ?? _emailController.text).trim();
    if (email.isNotEmpty) {
      context.go(
        Uri(path: '/login', queryParameters: {'email': email}).toString(),
      );
    } else {
      context.go('/login');
    }
  }

  Future<void> _handleSendCode({bool isResend = false}) async {
    if (!isResend && !_requestFormKey.currentState!.validate()) return;
    if (_submitting) return;

    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) return;

    setState(() => _submitting = true);
    try {
      final result = await ref
          .read(financeApiClientProvider)
          .forgotPassword(email: email);
      if (!mounted) return;

      setState(() {
        _codeSent = true;
        _expiresInMinutes = result.expiresInMinutes;
      });
      _startResendCooldown();

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.forgotPasswordCodeSentSnack)),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.forgotPasswordFailedFallback)),
        );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _handleResetPassword() async {
    if (!_resetFormKey.currentState!.validate() || _submitting) return;

    final email = _emailController.text.trim();
    setState(() => _submitting = true);
    try {
      await ref.read(financeApiClientProvider).resetPassword(
            email: email,
            code: _codeController.text.trim(),
            newPassword: _newPasswordController.text,
          );
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.resetPasswordSuccessSnack)),
        );
      _goBackToLogin(prefillEmail: email);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.l10n.resetPasswordFailedFallback)),
        );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Committed Sumi-Indigo Auth Header Band
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: palette.headerSurface,
                  border: Border(
                    bottom: BorderSide(color: palette.headerBorder, width: 1),
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            IconButton(
                              onPressed: _submitting
                                  ? null
                                  : () => _goBackToLogin(),
                              tooltip: l10n.btnBackToSignIn,
                              icon: Icon(
                                Icons.arrow_back,
                                color: palette.headerOnSurface,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 12, top: 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      _codeSent
                                          ? l10n.resetPasswordTitle
                                          : l10n.forgotPasswordTitle,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                        color: palette.headerOnSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _codeSent
                                        ? l10n.resetPasswordSubtitle
                                        : l10n.forgotPasswordSubtitle,
                                    style:
                                        theme.textTheme.bodyMedium?.copyWith(
                                      color: palette.headerOnSurfaceMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Clean Ledger Form Card
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: _codeSent
                            ? _buildVerifyAndResetForm(context)
                            : _buildRequestCodeForm(context),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCodeForm(BuildContext context) {
    final l10n = context.l10n;

    return Form(
      key: _requestFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleSendCode(),
            decoration: InputDecoration(
              labelText: l10n.fieldEmail,
              prefixIcon: const Icon(Icons.email_outlined),
            ),
            validator: (value) {
              final v = (value ?? '').trim();
              if (v.isEmpty || !v.contains('@')) {
                return l10n.validationValidEmail;
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submitting ? null : () => _handleSendCode(),
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(l10n.btnSendResetCode),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _submitting ? null : () => _goBackToLogin(),
              child: Text(l10n.btnBackToSignIn),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerifyAndResetForm(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.palette;
    final l10n = context.l10n;
    final email = _emailController.text.trim();

    return Form(
      key: _resetFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            decoration: BoxDecoration(
              color: palette.actionPrimarySoft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.hairline),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.mark_email_read_outlined,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.forgotPasswordCodeSentBanner(
                          email,
                          _expiresInMinutes,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.inkPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: _submitting
                              ? null
                              : () {
                                  _resendTimer?.cancel();
                                  setState(() {
                                    _codeSent = false;
                                    _resendSecondsRemaining = 0;
                                    _codeController.clear();
                                  });
                                },
                          child: Text(l10n.btnChangeEmail),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            style: theme.textTheme.titleMedium?.copyWith(
              letterSpacing: 4,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            decoration: InputDecoration(
              labelText: l10n.fieldVerificationCode,
              prefixIcon: const Icon(Icons.pin_outlined),
            ),
            validator: (value) {
              final digits = (value ?? '').trim();
              if (!RegExp(r'^[0-9]{6}$').hasMatch(digits)) {
                return l10n.validationVerificationCode;
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _newPasswordController,
            obscureText: _obscureNewPassword,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.fieldNewPassword,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                onPressed: () => setState(
                  () => _obscureNewPassword = !_obscureNewPassword,
                ),
                tooltip: _obscureNewPassword
                    ? l10n.showPasswordTooltip
                    : l10n.hidePasswordTooltip,
                icon: Icon(
                  _obscureNewPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '').length < 6) {
                return l10n.validationPasswordMin;
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _handleResetPassword(),
            decoration: InputDecoration(
              labelText: l10n.fieldConfirmPassword,
              prefixIcon: const Icon(Icons.lock_reset_outlined),
              suffixIcon: IconButton(
                onPressed: () => setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword,
                ),
                tooltip: _obscureConfirmPassword
                    ? l10n.showPasswordTooltip
                    : l10n.hidePasswordTooltip,
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if ((value ?? '') != _newPasswordController.text) {
                return l10n.validationPasswordsDoNotMatch;
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submitting ? null : _handleResetPassword,
            child: _submitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(l10n.btnResetPassword),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton(
                onPressed: (_submitting || _resendSecondsRemaining > 0)
                    ? null
                    : () => _handleSendCode(isResend: true),
                child: Text(
                  _resendSecondsRemaining > 0
                      ? l10n.btnResendCodeIn(_resendSecondsRemaining)
                      : l10n.btnResendCode,
                ),
              ),
              TextButton(
                onPressed: _submitting ? null : () => _goBackToLogin(),
                child: Text(l10n.btnBackToSignIn),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
