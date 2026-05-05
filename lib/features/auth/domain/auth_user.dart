/// Domain model for an authenticated user.
///
/// Backend-agnostic. The data layer maps Firebase / Supabase user objects
/// into this type so the rest of the app never depends on a specific SDK.
library;

/// An authenticated user.
class AuthUser {
  /// Construct an [AuthUser].
  const AuthUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.isEmailVerified = false,
  });

  /// Stable, opaque user identifier from the auth provider.
  final String id;

  /// Email address.
  final String email;

  /// Optional display name.
  final String? displayName;

  /// Optional avatar URL.
  final String? photoUrl;

  /// Whether the user has verified their email.
  final bool isEmailVerified;

  /// Anonymous representation suitable for logs (no PII beyond ID prefix).
  @override
  String toString() => 'AuthUser(${id.substring(0, id.length.clamp(0, 6))}…)';
}
