import 'dart:typed_data';

import 'package:cute_cuppas/coffee/coffee_cubit.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

class _MockCoffeeApiClient implements CoffeeApiClient {
  _MockCoffeeApiClient({this.imageUrl, this.shouldThrow = false});

  final String? imageUrl;
  final bool shouldThrow;

  @override
  Future<String> getRandomImageUrl() async {
    if (shouldThrow) throw Exception('API error');
    return imageUrl ?? 'https://vgv.com/coffee.jpg';
  }

  @override
  Future<Uint8List> fetchImageBytes(String url) {
    throw UnimplementedError();
  }

  @override
  CoffeeApiErrorStrings get errorStrings => throw UnimplementedError();
}

void main() {
  group('CoffeeCubit', () {
    test('emits loading then image when load succeeds', () async {
      final apiClient = _MockCoffeeApiClient(
        imageUrl: 'https://vgv.com/coffee.png',
      );
      final cubit = createTestCoffeeCubit(apiClient: apiClient);
      expect(
        cubit.state,
        isA<CoffeeState>().having((s) => s.loading, 'loading', true),
      );
      expect(
        cubit.stream,
        emits(
          isA<CoffeeState>()
              .having((s) => s.url, 'url', 'https://vgv.com/coffee.png')
              .having((s) => s.loading, 'loading', false),
        ),
      );
      await cubit.load();
    });

    test('emits loading then error when load fails', () async {
      final apiClient = _MockCoffeeApiClient(shouldThrow: true);
      final cubit = createTestCoffeeCubit(apiClient: apiClient);
      expect(
        cubit.state,
        isA<CoffeeState>().having((s) => s.loading, 'loading', true),
      );
      expect(
        cubit.stream,
        emits(
          isA<CoffeeState>()
              .having((s) => s.error, 'error', coffeeApiClientFailureMessage)
              .having((s) => s.loading, 'loading', false),
        ),
      );
      await cubit.load();
    });

    group('CoffeeState', () {
      test('toString contains error message', () {
        const state = CoffeeState(url: 'https://vgv.com/coffee.jpg');
        expect(state.toString(), contains('coffee.jpg'));
      });

      test('toString contains error message', () {
        const state = CoffeeState(error: 'test message');
        expect(state.toString(), contains('test message'));
      });

      test('toString contains loading bool', () {
        const stateComplete = CoffeeState();
        expect(stateComplete.toString(), contains('false'));
        const stateLoading = CoffeeState(loading: true);
        expect(stateLoading.toString(), contains('true'));
      });

      test('returns new state with passed-in values', () {
        const original = CoffeeState(
          url: 'https://vgv.com/coffee.png',
          error: 'foobar',
          loading: true,
        );
        final updated = original.copyWith(
          url: 'https://vgv.com/tea.jpg',
          error: 'foobarbaz',
          loading: false,
        );
        expect(updated.url, 'https://vgv.com/tea.jpg');
        expect(updated.error, 'foobarbaz');
        expect(updated.loading, false);
      });

      test('returns state with pre-existing values when all args are null', () {
        const original = CoffeeState(
          url: 'https://vgv.com/coffee.png',
          error: 'foobar',
          loading: true,
        );
        final updated = original.copyWith();
        expect(updated.url, 'https://vgv.com/coffee.png');
        expect(updated.error, 'foobar');
        expect(updated.loading, true);
      });
    });
  });
}
