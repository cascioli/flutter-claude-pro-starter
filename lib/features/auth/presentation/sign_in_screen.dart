/// Sign-in screen.
///
/// Canonical example showing:
///   * Riverpod state via AsyncValue
///   * Design tokens (no inline colors / spacing / styles)
///   * Responsive layout (different layout on phone vs tablet/desktop)
///   * Semantics for accessibility
///   * Explicit loading / error / success states
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/error/app_failure.dart';
import 'package:flutter_starter/design_system/components/primary_button.dart';
import 'package:flutter_starter/design_system/responsive/responsive.dart';
import 'package:flutter_starter/design_system/tokens/spacing.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in_notifier.dart';

/// Email + password sign-in screen.
class SignInScreen extends ConsumerStatefulWidget {
  /// Construct the [SignInScreen].
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(signInNotifierProvider.notifier).signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signInNotifierProvider);
    final isLoading = state.isLoading;

    // Show snackbar on error
    ref.listen<AsyncValue<Object?>>(signInNotifierProvider, (_, next) {
      if (next is AsyncError) {
        final failure = next.error;
        final message = failure is AuthFailure
            ? _localizedAuthMessage(failure)
            : 'An unexpected error occurred.';
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.responsive.pick(
                compact: 480,
                medium: 520,
                expanded: 480,
                large: 480,
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Semantics(
                  label: 'Sign in form',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Email'),
                        validator: _validateEmail,
                        enabled: !isLoading,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        decoration: const InputDecoration(labelText: 'Password'),
                        validator: _validatePassword,
                        enabled: !isLoading,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryButton(
                        label: 'Sign in',
                        isLoading: isLoading,
                        expand: true,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Password is required';
    if ((value ?? '').length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String _localizedAuthMessage(AuthFailure f) => switch (f.kind) {
        AuthFailureKind.invalidCredentials => 'Email or password is incorrect.',
        AuthFailureKind.emailAlreadyInUse => 'That email is already in use.',
        AuthFailureKind.userDisabled => 'This account has been disabled.',
        AuthFailureKind.sessionExpired => 'Please sign in again.',
        AuthFailureKind.mfaRequired => 'Multi-factor authentication required.',
        AuthFailureKind.unknown => 'Something went wrong. Please try again.',
      };
}
