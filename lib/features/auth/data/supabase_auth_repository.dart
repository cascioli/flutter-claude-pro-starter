/// Supabase implementation of [AuthRepository].
///
/// Maps Supabase `AuthException` cases into [AuthFailure] subtypes.
library;

import 'package:flutter_starter/core/error/app_failure.dart';
import 'package:flutter_starter/core/logger/app_logger.dart';
import 'package:flutter_starter/core/result/result.dart';
import 'package:flutter_starter/features/auth/domain/auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/auth_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

/// Supabase-backed [AuthRepository].
class SupabaseAuthRepository implements AuthRepository {
  /// Construct with an optional [sb.GoTrueClient] for testing.
  SupabaseAuthRepository({sb.GoTrueClient? client})
      : _auth = client ?? sb.Supabase.instance.client.auth;

  final sb.GoTrueClient _auth;

  @override
  Stream<AuthUser?> authStateChanges() =>
      _auth.onAuthStateChange.map((event) => _mapUser(event.session?.user));

  @override
  AuthUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<Result<AuthUser, AuthFailure>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = _mapUser(response.user);
      if (user == null) {
        return Result.err(_failure(AuthFailureKind.unknown, 'No user'));
      }
      return Result.ok(user);
    } on sb.AuthException catch (e, st) {
      return Result.err(_mapException(e, st));
    } catch (e, st) {
      AppLogger.error('signIn error', error: e, stackTrace: st);
      return Result.err(_failure(AuthFailureKind.unknown, e.toString(), e, st));
    }
  }

  @override
  Future<Result<AuthUser, AuthFailure>> signUpWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _auth.signUp(email: email, password: password);
      final user = _mapUser(response.user);
      if (user == null) {
        return Result.err(_failure(AuthFailureKind.unknown, 'No user'));
      }
      return Result.ok(user);
    } on sb.AuthException catch (e, st) {
      return Result.err(_mapException(e, st));
    }
  }

  @override
  Future<Result<void, AuthFailure>> sendPasswordReset(String email) async {
    try {
      await _auth.resetPasswordForEmail(email);
      return const Result.ok(null);
    } on sb.AuthException catch (e, st) {
      return Result.err(_mapException(e, st));
    }
  }

  @override
  Future<Result<void, AuthFailure>> signOut() async {
    try {
      await _auth.signOut();
      return const Result.ok(null);
    } catch (e, st) {
      AppLogger.warn('signOut error (clearing locally)', error: e, stackTrace: st);
      return const Result.ok(null);
    }
  }

  // ── mapping helpers ────────────────────────────────────────

  AuthUser? _mapUser(sb.User? u) {
    if (u == null) return null;
    return AuthUser(
      id: u.id,
      email: u.email ?? '',
      displayName: u.userMetadata?['name'] as String?,
      photoUrl: u.userMetadata?['avatar_url'] as String?,
      isEmailVerified: u.emailConfirmedAt != null,
    );
  }

  AuthFailure _mapException(sb.AuthException e, StackTrace st) {
    final msg = e.message.toLowerCase();
    final kind = switch (msg) {
      _ when msg.contains('invalid login') || msg.contains('invalid credentials') =>
        AuthFailureKind.invalidCredentials,
      _ when msg.contains('already registered') ||
          msg.contains('already exists') =>
        AuthFailureKind.emailAlreadyInUse,
      _ when msg.contains('disabled') => AuthFailureKind.userDisabled,
      _ when msg.contains('expired') => AuthFailureKind.sessionExpired,
      _ => AuthFailureKind.unknown,
    };
    return _failure(kind, e.message, e, st);
  }

  AuthFailure _failure(
    AuthFailureKind kind,
    String message, [
    Object? cause,
    StackTrace? st,
  ]) =>
      AuthFailure(kind: kind, message: message, cause: cause, stackTrace: st);
}
