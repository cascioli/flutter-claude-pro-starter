/// Contract for authentication operations.
///
/// Two implementations exist (Firebase and Supabase), wired in
/// `auth_providers.dart` based on `AppConfig.backend`. UI never depends
/// on a specific backend SDK — only on this interface.
library;

import 'package:flutter_starter/core/error/app_failure.dart';
import 'package:flutter_starter/core/result/result.dart';
import 'package:flutter_starter/features/auth/domain/auth_user.dart';

/// Authentication repository contract.
abstract interface class AuthRepository {
  /// Stream of the currently authenticated user, or null if signed out.
  ///
  /// Emits the latest known auth state on subscription, then on every change.
  Stream<AuthUser?> authStateChanges();

  /// Returns the currently signed-in user, if any. Synchronous read of cache.
  AuthUser? get currentUser;

  /// Sign in with email and password.
  Future<Result<AuthUser, AuthFailure>> signInWithPassword({
    required String email,
    required String password,
  });

  /// Create a new account with email and password.
  Future<Result<AuthUser, AuthFailure>> signUpWithPassword({
    required String email,
    required String password,
  });

  /// Send a password reset email.
  Future<Result<void, AuthFailure>> sendPasswordReset(String email);

  /// Sign the current user out.
  ///
  /// Always succeeds locally; even if the remote call fails, the local
  /// session is cleared.
  Future<Result<void, AuthFailure>> signOut();
}
