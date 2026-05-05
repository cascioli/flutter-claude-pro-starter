/// Firebase implementation of [AuthRepository].
///
/// Maps `FirebaseAuthException` codes into [AuthFailure] subtypes so the
/// rest of the app stays SDK-agnostic.
library;

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_starter/core/error/app_failure.dart';
import 'package:flutter_starter/core/logger/app_logger.dart';
import 'package:flutter_starter/core/result/result.dart';
import 'package:flutter_starter/features/auth/domain/auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/auth_user.dart';

/// Firebase-backed [AuthRepository].
class FirebaseAuthRepository implements AuthRepository {
  /// Construct with an optional [fb.FirebaseAuth] instance for testing.
  FirebaseAuthRepository({fb.FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? fb.FirebaseAuth.instance;

  final fb.FirebaseAuth _auth;

  @override
  Stream<AuthUser?> authStateChanges() =>
      _auth.authStateChanges().map(_mapUser);

  @override
  AuthUser? get currentUser => _mapUser(_auth.currentUser);

  @override
  Future<Result<AuthUser, AuthFailure>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _mapUser(cred.user);
      if (user == null) {
        return Result.err(_failure(AuthFailureKind.unknown, 'No user returned'));
      }
      return Result.ok(user);
    } on fb.FirebaseAuthException catch (e, st) {
      return Result.err(_mapException(e, st));
    } catch (e, st) {
      AppLogger.error('signIn unexpected error', error: e, stackTrace: st);
      return Result.err(_failure(AuthFailureKind.unknown, e.toString(), e, st));
    }
  }

  @override
  Future<Result<AuthUser, AuthFailure>> signUpWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = _mapUser(cred.user);
      if (user == null) {
        return Result.err(_failure(AuthFailureKind.unknown, 'No user returned'));
      }
      return Result.ok(user);
    } on fb.FirebaseAuthException catch (e, st) {
      return Result.err(_mapException(e, st));
    } catch (e, st) {
      return Result.err(_failure(AuthFailureKind.unknown, e.toString(), e, st));
    }
  }

  @override
  Future<Result<void, AuthFailure>> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return const Result.ok(null);
    } on fb.FirebaseAuthException catch (e, st) {
      return Result.err(_mapException(e, st));
    }
  }

  @override
  Future<Result<void, AuthFailure>> signOut() async {
    try {
      await _auth.signOut();
      return const Result.ok(null);
    } catch (e, st) {
      AppLogger.warn('signOut error (clearing locally anyway)', error: e, stackTrace: st);
      return const Result.ok(null);
    }
  }

  // ── mapping helpers ────────────────────────────────────────

  AuthUser? _mapUser(fb.User? u) {
    if (u == null) return null;
    return AuthUser(
      id: u.uid,
      email: u.email ?? '',
      displayName: u.displayName,
      photoUrl: u.photoURL,
      isEmailVerified: u.emailVerified,
    );
  }

  AuthFailure _mapException(fb.FirebaseAuthException e, StackTrace st) {
    final kind = switch (e.code) {
      'invalid-credential' || 'wrong-password' || 'user-not-found' =>
        AuthFailureKind.invalidCredentials,
      'email-already-in-use' => AuthFailureKind.emailAlreadyInUse,
      'user-disabled' => AuthFailureKind.userDisabled,
      'requires-recent-login' => AuthFailureKind.sessionExpired,
      'multi-factor-auth-required' => AuthFailureKind.mfaRequired,
      _ => AuthFailureKind.unknown,
    };
    return _failure(kind, e.message ?? e.code, e, st);
  }

  AuthFailure _failure(
    AuthFailureKind kind,
    String message, [
    Object? cause,
    StackTrace? st,
  ]) =>
      AuthFailure(kind: kind, message: message, cause: cause, stackTrace: st);
}
