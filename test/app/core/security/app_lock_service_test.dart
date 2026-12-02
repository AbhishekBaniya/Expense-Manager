import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:expense_manager/app/core/security/app_lock_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class MockLocalAuthentication extends Mock implements LocalAuthentication {}

class FakeAuthenticationOptions extends Fake implements AuthenticationOptions {}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late MockLocalAuthentication mockLocalAuth;
  late AppLockServiceImpl appLockService;

  const lockEnabledKey = 'app_lock_enabled_v1';
  const pinHashKey = 'app_lock_pin_hash_v1';
  const pinSaltKey = 'app_lock_pin_salt_v1';
  const bioEnabledKey = 'app_lock_bio_enabled_v1';

  setUpAll(() {
    registerFallbackValue(FakeAuthenticationOptions());
  });

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    mockLocalAuth = MockLocalAuthentication();

    appLockService = AppLockServiceImpl(
      storage: mockStorage,
      localAuth: mockLocalAuth,
    );
  });

  group('AppLockServiceImpl', () {
    group('isAppLockEnabled', () {
      test('returns true when app lock is enabled', () async {
        when(() => mockStorage.read(key: lockEnabledKey))
            .thenAnswer((_) async => 'true');

        expect(await appLockService.isAppLockEnabled(), isTrue);
      });

      test('returns false when app lock is disabled', () async {
        when(() => mockStorage.read(key: lockEnabledKey))
            .thenAnswer((_) async => 'false');

        expect(await appLockService.isAppLockEnabled(), isFalse);
      });

      test('returns false when stored value is null', () async {
        when(() => mockStorage.read(key: lockEnabledKey))
            .thenAnswer((_) async => null);

        expect(await appLockService.isAppLockEnabled(), isFalse);
      });

      test('returns false for an unexpected stored value', () async {
        when(() => mockStorage.read(key: lockEnabledKey))
            .thenAnswer((_) async => 'enabled');

        expect(await appLockService.isAppLockEnabled(), isFalse);
      });
    });

    group('isBiometricsEnabled', () {
      test('returns true when biometrics are enabled', () async {
        when(() => mockStorage.read(key: bioEnabledKey))
            .thenAnswer((_) async => 'true');

        expect(await appLockService.isBiometricsEnabled(), isTrue);
      });

      test('returns false when biometrics are disabled', () async {
        when(() => mockStorage.read(key: bioEnabledKey))
            .thenAnswer((_) async => 'false');

        expect(await appLockService.isBiometricsEnabled(), isFalse);
      });

      test('returns false when stored value is null', () async {
        when(() => mockStorage.read(key: bioEnabledKey))
            .thenAnswer((_) async => null);

        expect(await appLockService.isBiometricsEnabled(), isFalse);
      });

      test('returns false for an unexpected stored value', () async {
        when(() => mockStorage.read(key: bioEnabledKey))
            .thenAnswer((_) async => 'enabled');

        expect(await appLockService.isBiometricsEnabled(), isFalse);
      });
    });

    group('canCheckBiometrics', () {
      test(
        'returns true when device supports biometrics and can check them',
        () async {
          when(() => mockLocalAuth.isDeviceSupported())
              .thenAnswer((_) async => true);
          when(() => mockLocalAuth.canCheckBiometrics)
              .thenAnswer((_) async => true);

          expect(await appLockService.canCheckBiometrics(), isTrue);
        },
      );

      test('returns false when device is not supported', () async {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenAnswer((_) async => false);
        when(() => mockLocalAuth.canCheckBiometrics)
            .thenAnswer((_) async => true);

        expect(await appLockService.canCheckBiometrics(), isFalse);
      });

      test('returns false when biometrics cannot be checked', () async {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenAnswer((_) async => true);
        when(() => mockLocalAuth.canCheckBiometrics)
            .thenAnswer((_) async => false);

        expect(await appLockService.canCheckBiometrics(), isFalse);
      });

      test('returns false when both checks fail', () async {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenAnswer((_) async => false);
        when(() => mockLocalAuth.canCheckBiometrics)
            .thenAnswer((_) async => false);

        expect(await appLockService.canCheckBiometrics(), isFalse);
      });

      test(
        'returns false when device support check throws PlatformException',
        () async {
          when(() => mockLocalAuth.isDeviceSupported())
              .thenThrow(PlatformException(code: 'device_error'));

          expect(await appLockService.canCheckBiometrics(), isFalse);
        },
      );

      test('returns false when biometric availability check throws', () async {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenAnswer((_) async => true);
        when(() => mockLocalAuth.canCheckBiometrics)
            .thenThrow(PlatformException(code: 'biometric_error'));

        expect(await appLockService.canCheckBiometrics(), isFalse);
      });
    });

    group('enablePinLock', () {
      test('generates and stores salt, hash, and enabled state', () async {
        final storedValues = <String, String>{};

        when(
          () => mockStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((invocation) async {
          final key = invocation.namedArguments[#key] as String;
          final value = invocation.namedArguments[#value] as String;
          storedValues[key] = value;
        });

        await appLockService.enablePinLock('1234');

        expect(storedValues[pinSaltKey], isNotNull);
        expect(storedValues[pinHashKey], isNotNull);
        expect(storedValues[lockEnabledKey], 'true');

        final salt = storedValues[pinSaltKey]!;
        final expectedHash = sha256
            .convert(utf8.encode('$salt:1234'))
            .toString();

        expect(storedValues[pinHashKey], expectedHash);
      });

      test('generates a different salt when enabling PIN lock again', () async {
        final storedValues = <String, String>{};

        when(
          () => mockStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((invocation) async {
          storedValues[invocation.namedArguments[#key] as String] =
              invocation.namedArguments[#value] as String;
        });

        await appLockService.enablePinLock('1234');
        final firstSalt = storedValues[pinSaltKey];

        await appLockService.enablePinLock('1234');
        final secondSalt = storedValues[pinSaltKey];

        expect(firstSalt, isNotNull);
        expect(secondSalt, isNotNull);
        expect(secondSalt, isNot(firstSalt));
      });

      test('writes salt and hash before enabling app lock', () async {
        final writeOrder = <String>[];

        when(
          () => mockStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((invocation) async {
          writeOrder.add(invocation.namedArguments[#key] as String);
        });

        await appLockService.enablePinLock('1234');

        expect(writeOrder, [pinSaltKey, pinHashKey, lockEnabledKey]);
      });
    });

    group('disableAppLock', () {
      test(
        'deletes PIN salt and hash and disables app lock and biometrics',
        () async {
          when(() => mockStorage.delete(key: any(named: 'key')))
              .thenAnswer((_) async {});

          when(
            () => mockStorage.write(
              key: any(named: 'key'),
              value: any(named: 'value'),
            ),
          ).thenAnswer((_) async {});

          await appLockService.disableAppLock();

          verify(() => mockStorage.delete(key: pinSaltKey)).called(1);
          verify(() => mockStorage.delete(key: pinHashKey)).called(1);

          verify(() => mockStorage.write(key: lockEnabledKey, value: 'false'))
              .called(1);

          verify(() => mockStorage.write(key: bioEnabledKey, value: 'false'))
              .called(1);
        },
      );
    });

    group('setBiometricsEnabled', () {
      setUp(() {
        when(
          () => mockStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});
      });

      test('stores true when biometrics are enabled', () async {
        await appLockService.setBiometricsEnabled(true);

        verify(() => mockStorage.write(key: bioEnabledKey, value: 'true'))
            .called(1);
      });

      test('stores false when biometrics are disabled', () async {
        await appLockService.setBiometricsEnabled(false);

        verify(() => mockStorage.write(key: bioEnabledKey, value: 'false'))
            .called(1);
      });
    });

    group('verifyPin', () {
      const salt = 'test_salt_123';
      const correctPin = '1234';

      final correctHash = sha256
          .convert(utf8.encode('$salt:$correctPin'))
          .toString();

      test('returns true for a correct PIN', () async {
        when(() => mockStorage.read(key: pinSaltKey))
            .thenAnswer((_) async => salt);
        when(() => mockStorage.read(key: pinHashKey))
            .thenAnswer((_) async => correctHash);

        expect(await appLockService.verifyPin(correctPin), isTrue);
      });

      test('returns false for an incorrect PIN', () async {
        when(() => mockStorage.read(key: pinSaltKey))
            .thenAnswer((_) async => salt);
        when(() => mockStorage.read(key: pinHashKey))
            .thenAnswer((_) async => correctHash);

        expect(await appLockService.verifyPin('9999'), isFalse);
      });

      test('returns false when salt is missing', () async {
        when(() => mockStorage.read(key: pinSaltKey))
            .thenAnswer((_) async => null);
        when(() => mockStorage.read(key: pinHashKey))
            .thenAnswer((_) async => correctHash);

        expect(await appLockService.verifyPin(correctPin), isFalse);
      });

      test('returns false when PIN hash is missing', () async {
        when(() => mockStorage.read(key: pinSaltKey))
            .thenAnswer((_) async => salt);
        when(() => mockStorage.read(key: pinHashKey))
            .thenAnswer((_) async => null);

        expect(await appLockService.verifyPin(correctPin), isFalse);
      });

      test('returns false when both salt and hash are missing', () async {
        when(() => mockStorage.read(key: pinSaltKey))
            .thenAnswer((_) async => null);
        when(() => mockStorage.read(key: pinHashKey))
            .thenAnswer((_) async => null);

        expect(await appLockService.verifyPin(correctPin), isFalse);
      });
    });

    group('authenticateWithBiometrics', () {
      void mockBiometricsAvailable() {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenAnswer((_) async => true);
        when(() => mockLocalAuth.canCheckBiometrics)
            .thenAnswer((_) async => true);
      }

      test('returns true when biometric authentication succeeds', () async {
        mockBiometricsAvailable();

        when(
          () => mockLocalAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((_) async => true);

        expect(await appLockService.authenticateWithBiometrics(), isTrue);

        verify(
          () => mockLocalAuth.authenticate(
            localizedReason: 'Authenticate to unlock Expense Manager',
            options: any(named: 'options'),
          ),
        ).called(1);
      });

      test('returns false when biometric authentication fails', () async {
        mockBiometricsAvailable();

        when(
          () => mockLocalAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          ),
        ).thenAnswer((_) async => false);

        expect(await appLockService.authenticateWithBiometrics(), isFalse);
      });

      test('returns false when biometrics are unavailable', () async {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenAnswer((_) async => false);
        when(() => mockLocalAuth.canCheckBiometrics)
            .thenAnswer((_) async => true);

        expect(await appLockService.authenticateWithBiometrics(), isFalse);

        verifyNever(
          () => mockLocalAuth.authenticate(
            localizedReason: any(named: 'localizedReason'),
            options: any(named: 'options'),
          ),
        );
      });

      test('returns false when biometric availability check throws', () async {
        when(() => mockLocalAuth.isDeviceSupported())
            .thenThrow(PlatformException(code: 'device_error'));

        expect(await appLockService.authenticateWithBiometrics(), isFalse);
      });

      test(
        'returns false when authentication throws PlatformException',
        () async {
          mockBiometricsAvailable();

          when(
            () => mockLocalAuth.authenticate(
              localizedReason: any(named: 'localizedReason'),
              options: any(named: 'options'),
            ),
          ).thenThrow(PlatformException(code: 'authentication_error'));

          expect(await appLockService.authenticateWithBiometrics(), isFalse);
        },
      );

      test(
        'uses biometric-only authentication with sticky auth enabled',
        () async {
          mockBiometricsAvailable();

          when(
            () => mockLocalAuth.authenticate(
              localizedReason: any(named: 'localizedReason'),
              options: any(named: 'options'),
            ),
          ).thenAnswer((_) async => true);

          await appLockService.authenticateWithBiometrics();

          final captured =
              verify(
                    () => mockLocalAuth.authenticate(
                      localizedReason: any(named: 'localizedReason'),
                      options: captureAny<AuthenticationOptions>(
                        named: 'options',
                      ),
                    ),
                  ).captured.single
                  as AuthenticationOptions;

          expect(captured.biometricOnly, isTrue);
          expect(captured.stickyAuth, isTrue);
        },
      );
    });
  });
}
