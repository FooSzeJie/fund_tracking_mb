import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/finance_api_service.dart';
import '../../../../core/state/finance_ui_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_alert.dart';
import '../../../../core/widgets/searchable_currency_picker.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _revenueController = TextEditingController(text: '0');
  String _baseCurrency = 'MYR';
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _emailConflictError;
  String? _registrationIdempotencyKey;

  @override
  void initState() {
    super.initState();
    // Wake Cloud Run in the background while the user fills in the form.
    unawaited(ref.read(financeApiClientProvider).warmUp());
  }

  static String _generateIdempotencyKey() {
    final rand = Random.secure();
    final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // RFC 4122 version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 variant
    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _revenueController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_emailConflictError != null) {
      setState(() => _emailConflictError = null);
    }
    if (!_formKey.currentState!.validate() || _submitting) return;
    final idempotencyKey =
        _registrationIdempotencyKey ??= _generateIdempotencyKey();
    setState(() => _submitting = true);
    try {
      final parsedRev = double.tryParse(_revenueController.text.trim()) ?? 0;
      await ref.read(financeUiProvider.notifier).register(
            displayName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passwordController.text,
            baseCurrency: _baseCurrency,
            defaultMonthlyRevenue: parsedRev,
            idempotencyKey: idempotencyKey,
          );
      _registrationIdempotencyKey = null;
      if (!mounted) return;
      context.go('/home');
    } on ApiException catch (e) {
      if (!e.isTransientConnectionFailure) {
        _registrationIdempotencyKey = null;
      }
      if (!mounted) return;
      if (e.isConflict) {
        final msg = context.l10n.registerEmailExistsError;
        setState(() => _emailConflictError = msg);
        AppAlert.error(context, msg);
      } else {
        AppAlert.error(context, e.message);
      }
    } catch (_) {
      if (!mounted) return;
      AppAlert.error(context, context.l10n.registerFailedFallback);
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
              // Committed Sumi-Indigo Header Band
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
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                l10n.registerTitle,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: palette.headerOnSurface,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.registerSubtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: palette.headerOnSurfaceMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Form Area
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextFormField(
                                controller: _nameController,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.fieldFullName,
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                                validator: (value) {
                                  if ((value ?? '').trim().isEmpty) {
                                    return l10n.validationEnterYourName;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  _registrationIdempotencyKey = null;
                                  if (_emailConflictError != null) {
                                    setState(() => _emailConflictError = null);
                                  }
                                },
                                decoration: InputDecoration(
                                  labelText: l10n.fieldEmail,
                                  prefixIcon: const Icon(Icons.email_outlined),
                                  errorText: _emailConflictError,
                                ),
                                validator: (value) {
                                  final v = (value ?? '').trim();
                                  if (v.isEmpty || !v.contains('@')) {
                                    return l10n.validationValidEmail;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.next,
                                onChanged: (_) {
                                  _registrationIdempotencyKey = null;
                                },
                                decoration: InputDecoration(
                                  labelText: l10n.fieldPassword,
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                    tooltip: _obscurePassword
                                        ? l10n.showPasswordTooltip
                                        : l10n.hidePasswordTooltip,
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if ((value ?? '').length < 6) {
                                    return l10n.validationUseMinChars;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: SearchableCurrencyField(
                                      label: l10n.commonCurrency,
                                      value: _baseCurrency,
                                      currencies: ref
                                          .watch(financeUiProvider)
                                          .availableCurrencies,
                                      onChanged: (value) => setState(
                                        () => _baseCurrency = value,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 3,
                                    child: TextFormField(
                                      controller: _revenueController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: l10n.profileDefaultRevenue,
                                      ),
                                      validator: (value) {
                                        final parsed = double.tryParse(
                                          (value ?? '').trim(),
                                        );
                                        if (parsed == null || parsed < 0) {
                                          return l10n
                                              .validationNonNegativeAmount;
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: _submitting ? null : _handleRegister,
                                child: _submitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(l10n.btnCreateAccount),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.registerHaveAccount,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                  TextButton(
                                    onPressed: () => context.go('/login'),
                                    child: Text(l10n.btnSignInLink),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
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
}
