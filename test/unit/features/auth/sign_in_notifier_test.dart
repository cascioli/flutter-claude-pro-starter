/// Tests for [SignInNotifier].
///
/// Demonstrates the canonical testing pattern:
///   * mock the repository with mocktail
///   * override the provider in a ProviderContainer
///   * drive the notifier and assert AsyncValue state transitions
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/core/error/app_failure.dart';
import 'package:flutter_starter/core/result/result.dart';
import 'package:flutter_starter/features/auth/data/auth_providers.dart';
import 'package:flutter_starter/features/auth/domain/auth_repository.dart';
import 'package:flutter_starter/features/auth/domain/auth_user.dart';
import 'package:flutter_starter/features/auth/presentation/sign_in_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repo;
  late ProviderContainer container;

  const testUser = AuthUser(id: 'u_123', email: 'test@example.com');

  setUp(() {
    repo = _MockAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
  });

  group('SignInNotifier.signIn', () {
    test('emits loading then data on success', () async {
      when(
        () => repo.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Result.ok(testUser));

      final states = <AsyncValue<AuthUser?>>[];
      container.listen(
        signInNotifierProvider,
        (_, next) => states.add(next),
        fireImmediately: true,
      );

      await container
          .read(signInNotifierProvider.notifier)
          .signIn(email: 'test@example.com', password: 'secret123');

      expect(states.first, isA<AsyncData<AuthUser?>>());
      expect(states.any((s) => s.isLoading), isTrue);
      expect(states.last.value, testUser);
    });

    test('emits loading then error on AuthFailure', () async {
      const failure = AuthFailure(
        kind: AuthFailureKind.invalidCredentials,
        message: 'wrong password',
      );
      when(
        () => repo.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Result.err(failure));

      await container
          .read(signInNotifierProvider.notifier)
          .signIn(email: 'test@example.com', password: 'bad');

      final state = container.read(signInNotifierProvider);
      expect(state, isA<AsyncError<AuthUser?>>());
      expect(state.error, failure);
    });

    test('reset clears the error state', () async {
      const failure = AuthFailure(
        kind: AuthFailureKind.unknown,
        message: 'x',
      );
      when(
        () => repo.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async => const Result.err(failure));

      await container
          .read(signInNotifierProvider.notifier)
          .signIn(email: 'a@b.co', password: 'xxxxxx');
      expect(container.read(signInNotifierProvider).hasError, isTrue);

      container.read(signInNotifierProvider.notifier).reset();
      expect(container.read(signInNotifierProvider).value, isNull);
      expect(container.read(signInNotifierProvider).hasError, isFalse);
    });
  });
}
