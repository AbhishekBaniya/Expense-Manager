import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:expense_manager/app/core/network/network_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockConnectivity extends Mock implements Connectivity {}

void main() {
  late MockConnectivity mockConnectivity;
  late NetworkInfoImpl networkInfo;

  setUp(() {
    mockConnectivity = MockConnectivity();
    networkInfo = NetworkInfoImpl(mockConnectivity);
  });

  group('NetworkInfoImpl', () {
    group('isConnected', () {
      test('returns true when connected through mobile', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.mobile]);

        expect(await networkInfo.isConnected, isTrue);
      });

      test('returns true when connected through Wi-Fi', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.wifi]);

        expect(await networkInfo.isConnected, isTrue);
      });

      test('returns true when connected through ethernet', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.ethernet]);

        expect(await networkInfo.isConnected, isTrue);
      });

      test('returns false when there is no connection', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.none]);

        expect(await networkInfo.isConnected, isFalse);
      });

      test('returns false for Bluetooth-only connectivity', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.bluetooth]);

        expect(await networkInfo.isConnected, isFalse);
      });

      test('returns false for VPN-only connectivity', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.vpn]);

        expect(await networkInfo.isConnected, isFalse);
      });

      test(
        'returns true when at least one result is an active connection',
        () async {
          when(() => mockConnectivity.checkConnectivity()).thenAnswer(
            (_) async => [
              ConnectivityResult.bluetooth,
              ConnectivityResult.wifi,
              ConnectivityResult.vpn,
            ],
          );

          expect(await networkInfo.isConnected, isTrue);
        },
      );

      test('returns false when the results list is empty', () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => []);

        expect(await networkInfo.isConnected, isFalse);
      });
    });

    group('onConnectivityChanged', () {
      test('emits true for mobile connectivity', () async {
        when(() => mockConnectivity.onConnectivityChanged)
            .thenAnswer((_) => Stream.value([ConnectivityResult.mobile]));

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([true]),
        );
      });

      test('emits true for Wi-Fi connectivity', () async {
        when(() => mockConnectivity.onConnectivityChanged)
            .thenAnswer((_) => Stream.value([ConnectivityResult.wifi]));

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([true]),
        );
      });

      test('emits true for ethernet connectivity', () async {
        when(() => mockConnectivity.onConnectivityChanged)
            .thenAnswer((_) => Stream.value([ConnectivityResult.ethernet]));

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([true]),
        );
      });

      test('emits false when disconnected', () async {
        when(() => mockConnectivity.onConnectivityChanged)
            .thenAnswer((_) => Stream.value([ConnectivityResult.none]));

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([false]),
        );
      });

      test('emits false for Bluetooth-only connectivity', () async {
        when(() => mockConnectivity.onConnectivityChanged)
            .thenAnswer((_) => Stream.value([ConnectivityResult.bluetooth]));

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([false]),
        );
      });

      test('emits false for an empty results list', () async {
        when(() => mockConnectivity.onConnectivityChanged)
            .thenAnswer((_) => Stream.value([]));

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([false]),
        );
      });

      test('maps multiple connectivity changes correctly', () async {
        when(() => mockConnectivity.onConnectivityChanged).thenAnswer(
          (_) => Stream.fromIterable([
            [ConnectivityResult.wifi],
            [ConnectivityResult.none],
            [ConnectivityResult.mobile],
            [ConnectivityResult.bluetooth],
            [ConnectivityResult.ethernet],
          ]),
        );

        await expectLater(
          networkInfo.onConnectivityChanged,
          emitsInOrder([true, false, true, false, true]),
        );
      });
    });
  });
}
