/// Riverpod wiring for auth.
///
/// Exposes the [AuthRepository] interface (never the impl) and a notifier
/// that the UI watches for the current user.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/app.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:flutter_starter/features/auth/data/firebase_auth_repository.dart';
import 'package:flutter_starter/features/auth/data/supabase_auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/auth_user.dart';

/// Provides the active [AuthRepository] based on [AppConfig.backend].
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final config = ref.watch(appConfigProvider);
  return switch (config.backend) {
    BackendProvider.firebase => FirebaseAuthRepository(),
    BackendProvider.supabase => SupabaseAuthRepository(),
  };
});

/// Stream of the currently authenticated user. Emits null when signed out.
final currentUserProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Whether the user is currently signed in.
///
/// `null` while loading; `true`/`false` once resolved.
final isSignedInProvider = Provider<bool?>((ref) {
  return ref.watch(currentUserProvider).when(
        data: (user) => user != null,
        loading: () => null,
        error: (_, __) => false,
      );
});
