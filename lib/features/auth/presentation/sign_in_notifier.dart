/// Notifier for the sign-in flow.
///
/// Demonstrates the canonical pattern:
///   * call repository (returns `Result<S, AuthFailure>`)
///   * pattern-match into `AsyncData` (success) or `AsyncError` (failure)
///   * UI watches the AsyncValue and renders states explicitly
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/result/result.dart';
import 'package:flutter_starter/features/auth/data/auth_providers.dart';
import 'package:flutter_starter/features/auth/domain/auth_user.dart';

/// AsyncNotifier driving the sign-in screen.
class SignInNotifier extends AutoDisposeAsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async => null;

  /// Attempt sign-in. UI should `ref.read(signInNotifierProvider.notifier).signIn(...)`
  /// and `ref.watch(signInNotifierProvider)` for the resulting AsyncValue.
  Future<void> signIn({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await ref
        .read(authRepositoryProvider)
        .signInWithPassword(email: email, password: password);

    state = switch (result) {
      Ok(:final value) => AsyncData(value),
      Err(:final failure) => AsyncError(failure, failure.stackTrace ?? StackTrace.current),
    };
  }

  /// Reset the notifier to its initial state (clear errors).
  void reset() => state = const AsyncData(null);
}

/// Provides the [SignInNotifier].
final signInNotifierProvider =
    AsyncNotifierProvider.autoDispose<SignInNotifier, AuthUser?>(
  SignInNotifier.new,
);
