/// Result type for explicit success/failure flows.
///
/// Prefer this over throwing exceptions in repositories, use cases, and
/// notifiers. UI layer can pattern-match with `switch` to render states.
///
/// Example:
/// ```dart
/// Future<Result<User, AppFailure>> signIn(String email, String password) async {
///   try {
///     final user = await _authClient.signIn(email, password);
///     return Result.ok(user);
///   } on FirebaseAuthException catch (e, st) {
///     return Result.err(AppFailure.fromFirebaseAuth(e, st));
///   }
/// }
///
/// // In a notifier:
/// final result = await ref.read(authRepositoryProvider).signIn(email, pwd);
/// switch (result) {
///   case Ok(:final value):    state = AsyncData(value);
///   case Err(:final failure): state = AsyncError(failure, failure.stackTrace);
/// }
/// ```
library;

import 'package:flutter_starter/core/error/app_failure.dart';

/// Sealed result wrapping either success [S] or [AppFailure].
sealed class Result<S, F extends AppFailure> {
  const Result();

  /// Construct a success result.
  const factory Result.ok(S value) = Ok<S, F>;

  /// Construct a failure result.
  const factory Result.err(F failure) = Err<S, F>;

  /// True if this is a success.
  bool get isOk => this is Ok<S, F>;

  /// True if this is a failure.
  bool get isErr => this is Err<S, F>;

  /// Returns the success value or null.
  S? get valueOrNull => switch (this) {
        Ok(:final value) => value,
        Err() => null,
      };

  /// Returns the failure or null.
  F? get failureOrNull => switch (this) {
        Ok() => null,
        Err(:final failure) => failure,
      };

  /// Map the success value, preserving failures.
  Result<T, F> map<T>(T Function(S value) transform) => switch (this) {
        Ok(:final value) => Result.ok(transform(value)),
        Err(:final failure) => Result.err(failure),
      };

  /// Chain another fallible operation.
  Future<Result<T, F>> flatMapAsync<T>(
    Future<Result<T, F>> Function(S value) transform,
  ) async =>
      switch (this) {
        Ok(:final value) => transform(value),
        Err(:final failure) => Result.err(failure),
      };
}

/// Success branch.
final class Ok<S, F extends AppFailure> extends Result<S, F> {
  /// Wraps a successful [value].
  const Ok(this.value);

  /// The success value.
  final S value;
}

/// Failure branch.
final class Err<S, F extends AppFailure> extends Result<S, F> {
  /// Wraps a [failure].
  const Err(this.failure);

  /// The failure.
  final F failure;
}
