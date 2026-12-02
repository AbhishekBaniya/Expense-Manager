import 'dart:convert';

import 'package:expense_manager/app/core/security/encryption_key_manager.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late MockFlutterSecureStorage mockSecureStorage;
  late EncryptionKeyManager keyManager;

  const storageKey = 'expense_manager_sqlcipher_key_v1';

  setUp(() {
    mockSecureStorage = MockFlutterSecureStorage();

    keyManager = EncryptionKeyManager(secureStorage: mockSecureStorage);
  });

  group('EncryptionKeyManager', () {
    group('getOrCreateDatabaseKey', () {
      test('returns existing key when it is already stored', () async {
        const existingKey = 'existing_database_encryption_key';

        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => existingKey);

        final result = await keyManager.getOrCreateDatabaseKey();

        expect(result, existingKey);

        verify(() => mockSecureStorage.read(key: storageKey)).called(1);

        verifyNever(
          () => mockSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        );
      });

      test('generates and stores a key when no key exists', () async {
        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => null);

        when(
          () => mockSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});

        final result = await keyManager.getOrCreateDatabaseKey();

        expect(result, isNotEmpty);

        verify(() => mockSecureStorage.write(key: storageKey, value: result))
            .called(1);
      });

      test('generates a 256-bit key containing 32 bytes', () async {
        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => null);

        when(
          () => mockSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});

        final result = await keyManager.getOrCreateDatabaseKey();

        final decodedBytes = base64Url.decode(result);

        expect(decodedBytes, hasLength(32));
      });

      test('generates a Base64 URL encoded key', () async {
        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => null);

        when(
          () => mockSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});

        final result = await keyManager.getOrCreateDatabaseKey();

        expect(() => base64Url.decode(result), returnsNormally);
      });

      test('generates a new key when stored key is empty', () async {
        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => '');

        when(
          () => mockSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async {});

        final result = await keyManager.getOrCreateDatabaseKey();

        expect(result, isNotEmpty);
        expect(base64Url.decode(result), hasLength(32));

        verify(() => mockSecureStorage.write(key: storageKey, value: result))
            .called(1);
      });

      test('does not overwrite an existing non-empty key', () async {
        const existingKey = 'previous_database_key';

        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => existingKey);

        final result = await keyManager.getOrCreateDatabaseKey();

        expect(result, existingKey);

        verifyNever(
          () => mockSecureStorage.write(
            key: storageKey,
            value: any(named: 'value'),
          ),
        );
      });

      test('uses the same stored key on subsequent calls', () async {
        const existingKey = 'persistent_database_key';

        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => existingKey);

        final firstResult = await keyManager.getOrCreateDatabaseKey();
        final secondResult = await keyManager.getOrCreateDatabaseKey();

        expect(firstResult, existingKey);
        expect(secondResult, existingKey);
        expect(firstResult, secondResult);

        verify(() => mockSecureStorage.read(key: storageKey)).called(2);
      });

      test('propagates secure storage read exceptions', () async {
        when(() => mockSecureStorage.read(key: storageKey))
            .thenThrow(Exception('Secure storage read failed'));

        expect(
          () => keyManager.getOrCreateDatabaseKey(),
          throwsA(isA<Exception>()),
        );
      });

      test('propagates secure storage write exceptions', () async {
        when(() => mockSecureStorage.read(key: storageKey))
            .thenAnswer((_) async => null);

        when(
          () => mockSecureStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenThrow(Exception('Secure storage write failed'));

        expect(
          () => keyManager.getOrCreateDatabaseKey(),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}
