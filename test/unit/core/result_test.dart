/// Tests for [Result] sealed type behavior.
library;

import 'package:flutter_starter/core/error/app_failure.dart';
import 'package:flutter_starter/core/result/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Ok exposes value via valueOrNull and isOk', () {
      const result = Result<int, AppFailure>.ok(42);
      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.failureOrNull, isNull);
    });

    test('Err exposes failure via failureOrNull and isErr', () {
      const failure = NotFoundFailure(message: 'gone');
      const result = Result<int, AppFailure>.err(failure);
      expect(result.isErr, isTrue);
      expect(result.isOk, isFalse);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, same(failure));
    });

    test('map transforms Ok value, preserves Err', () {
      const ok = Result<int, AppFailure>.ok(10);
      final mapped = ok.map((v) => v * 2);
      expect(mapped.valueOrNull, 20);

      const err = Result<int, AppFailure>.err(
        NotFoundFailure(message: 'nope'),
      );
      final mappedErr = err.map((v) => v * 2);
      expect(mappedErr.isErr, isTrue);
    });

    test('flatMapAsync chains successful operations', () async {
      const start = Result<int, AppFailure>.ok(5);
      final chained = await start.flatMapAsync<String>(
        (v) async => Result.ok('value=$v'),
      );
      expect(chained.valueOrNull, 'value=5');
    });

    test('flatMapAsync short-circuits on Err', () async {
      const start = Result<int, AppFailure>.err(
        NotFoundFailure(message: 'x'),
      );
      var called = false;
      final chained = await start.flatMapAsync<String>((v) async {
        called = true;
        return const Result.ok('unused');
      });
      expect(called, isFalse);
      expect(chained.isErr, isTrue);
    });
  });
}
