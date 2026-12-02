import 'package:expense_manager/app/core/error/failures.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Failure', () {
    test('stores the provided message', () {
      const failure = CacheFailure('Cache error');

      expect(failure.message, 'Cache error');
    });

    test('returns message in props', () {
      const failure = CacheFailure('Test error');

      expect(failure.props, ['Test error']);
    });

    test('supports equality based on message', () {
      const failure1 = CacheFailure('Same error');
      const failure2 = CacheFailure('Same error');

      expect(failure1, equals(failure2));
    });

    test('detects inequality when messages differ', () {
      const failure1 = CacheFailure('Error one');
      const failure2 = CacheFailure('Error two');

      expect(failure1, isNot(equals(failure2)));
    });

    test('supports hashCode equality', () {
      const failure1 = CacheFailure('Same error');
      const failure2 = CacheFailure('Same error');

      expect(failure1.hashCode, failure2.hashCode);
    });
  });

  group('CacheFailure', () {
    test('creates CacheFailure correctly', () {
      const failure = CacheFailure('Cache error');

      expect(failure.message, 'Cache error');
      expect(failure, isA<Failure>());
    });
  });

  group('ServerFailure', () {
    test('creates ServerFailure correctly', () {
      const failure = ServerFailure('Server error');

      expect(failure.message, 'Server error');
      expect(failure, isA<Failure>());
    });
  });

  group('SyncFailure', () {
    test('creates SyncFailure correctly', () {
      const failure = SyncFailure('Sync error');

      expect(failure.message, 'Sync error');
      expect(failure, isA<Failure>());
    });
  });

  group('ValidationFailure', () {
    test('creates ValidationFailure correctly', () {
      const failure = ValidationFailure('Validation error');

      expect(failure.message, 'Validation error');
      expect(failure, isA<Failure>());
    });
  });

  group('AuthFailure', () {
    test('creates AuthFailure correctly', () {
      const failure = AuthFailure('Authentication error');

      expect(failure.message, 'Authentication error');
      expect(failure, isA<Failure>());
    });
  });

  group('Failure polymorphism', () {
    test('all failure types can be treated as Failure', () {
      const failures = <Failure>[
        CacheFailure('Cache'),
        ServerFailure('Server'),
        SyncFailure('Sync'),
        ValidationFailure('Validation'),
        AuthFailure('Auth'),
      ];

      expect(failures, hasLength(5));

      for (final failure in failures) {
        expect(failure, isA<Failure>());
        expect(failure.message, isNotEmpty);
        expect(failure.props, [failure.message]);
      }
    });
  });
}
