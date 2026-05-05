/// Application-wide failure types.
///
/// Use these instead of letting raw exceptions propagate to the UI.
/// Repositories catch external exceptions and convert them to [AppFailure]
/// subtypes; notifiers and use cases pass them through `Result<S, AppFailure>`.
library;

/// Base type for any expected failure surfaced to users.
sealed class AppFailure {
  /// Construct an [AppFailure].
  const AppFailure({
    required this.message,
    this.cause,
    this.stackTrace,
  });

  /// Human-readable message (already localized when surfaced to UI).
  final String message;

  /// Original exception, if any.
  final Object? cause;

  /// Stack trace at the point of capture, if any.
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType: $message';
}

/// Network-related failure (no connectivity, timeout, 5xx server error).
final class NetworkFailure extends AppFailure {
  /// Construct a [NetworkFailure].
  const NetworkFailure({
    required super.message,
    this.statusCode,
    super.cause,
    super.stackTrace,
  });

  /// HTTP status code, if known.
  final int? statusCode;
}

/// Authentication failure (wrong credentials, expired token, MFA required).
final class AuthFailure extends AppFailure {
  /// Construct an [AuthFailure].
  const AuthFailure({
    required super.message,
    required this.kind,
    super.cause,
    super.stackTrace,
  });

  /// Specific kind of auth failure.
  final AuthFailureKind kind;
}

/// Categorisation of auth failures.
enum AuthFailureKind {
  /// Email/password incorrect or user not found.
  invalidCredentials,

  /// Email already in use during signup.
  emailAlreadyInUse,

  /// User account disabled / banned.
  userDisabled,

  /// Token expired or revoked.
  sessionExpired,

  /// MFA challenge required.
  mfaRequired,

  /// Catch-all.
  unknown,
}

/// Validation failure for user-supplied data.
final class ValidationFailure extends AppFailure {
  /// Construct a [ValidationFailure].
  const ValidationFailure({
    required super.message,
    required this.fieldErrors,
  });

  /// Map of `field name -> error message`.
  final Map<String, String> fieldErrors;
}

/// Failure caused by missing or insufficient permissions.
final class PermissionFailure extends AppFailure {
  /// Construct a [PermissionFailure].
  const PermissionFailure({required super.message, super.cause});
}

/// Failure when a requested resource doesn't exist.
final class NotFoundFailure extends AppFailure {
  /// Construct a [NotFoundFailure].
  const NotFoundFailure({required super.message});
}

/// Last-resort failure for unexpected / unmapped errors.
///
/// These should be rare; see them in logs as a signal to add a more
/// specific failure type.
final class UnknownFailure extends AppFailure {
  /// Construct an [UnknownFailure].
  const UnknownFailure({
    super.message = 'An unexpected error occurred.',
    super.cause,
    super.stackTrace,
  });
}
