import 'package:peak_core/peak_core.dart';
import 'package:test/test.dart';

void main() {
  const failure = Failure('validation.test', 'test failure');

  group('Result', () {
    test('ok holds its value', () {
      const result = Result<int>.ok(3);
      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result, const Ok<int>(3));
    });

    test('err holds its failure', () {
      const result = Result<int>.err(failure);
      expect(result.isOk, isFalse);
      expect(result.isErr, isTrue);
      expect(result, const Err<int>(failure));
    });

    test('fold picks the matching branch', () {
      String describe(Result<int> r) =>
          r.fold(ok: (v) => 'ok $v', err: (f) => 'err ${f.code}');

      expect(describe(const Result.ok(1)), 'ok 1');
      expect(describe(const Result.err(failure)), 'err validation.test');
    });

    test('map transforms ok and passes err through', () {
      expect(const Result<int>.ok(2).map((v) => v * 10), const Ok<int>(20));
      expect(
        const Result<int>.err(failure).map((v) => v * 10),
        const Err<int>(failure),
      );
    });
  });

  group('Failure', () {
    test('equality is by code and message', () {
      expect(failure, const Failure('validation.test', 'test failure'));
      expect(failure, isNot(const Failure('validation.other', 'test failure')));
    });
  });
}
