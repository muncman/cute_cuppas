import 'dart:typed_data';

import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('CoffeeApiClient', () {
    late Dio dio;
    late CoffeeApiClient apiClient;

    setUp(() {
      dio = _MockDio();
      apiClient = CoffeeApiClient(
        dio,
        errorStrings: (
          malformed: 'Malformed response.',
          status: 'Unexpected status',
          network: 'Network error',
          unexpected: 'Unexpected error',
        ),
      );
    });

    test('returns file url on 200 with valid JSON', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          statusCode: 200,
          data: {'file': 'https://vgv.com/coffee.jpg'},
        ),
      );

      final url = await apiClient.getRandomImageUrl();
      expect(url, equals('https://vgv.com/coffee.jpg'));
    });

    test('throws on non-200', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          statusCode: 500,
          data: const {},
        ),
      );

      expect(
        apiClient.getRandomImageUrl(),
        throwsA(
          isA<CoffeeApiException>().having(
            (e) => e.message,
            'message',
            contains('Unexpected status'),
          ),
        ),
      );
    });

    test('throws on missing "file" key', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(),
          statusCode: 200,
          data: const {},
        ),
      );

      expect(
        apiClient.getRandomImageUrl(),
        throwsA(
          isA<CoffeeApiException>().having(
            (e) => e.message,
            'message',
            contains('Malformed response.'),
          ),
        ),
      );
    });

    test('wraps DioException into CoffeeApiException', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionTimeout,
          message: 'timeout',
        ),
      );

      expect(
        apiClient.getRandomImageUrl(),
        throwsA(
          isA<CoffeeApiException>().having(
            (e) => e.message,
            'message',
            contains('Network error'),
          ),
        ),
      );
    });

    test('wraps exception into CoffeeApiException', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(Exception('test fail'));

      expect(
        apiClient.getRandomImageUrl(),
        throwsA(
          isA<CoffeeApiException>().having(
            (e) => e.message,
            'message',
            contains('test fail'),
          ),
        ),
      );
    });

    group('fetchImageBytes', () {
      test('returns bytes on 200', () async {
        final bytes = [1, 2, 3, 4];
        when(
          () => dio.get<List<int>>(
            any(),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<List<int>>(
            requestOptions: RequestOptions(),
            statusCode: 200,
            data: bytes,
          ),
        );

        final result = await apiClient.fetchImageBytes(
          'https://vgv.com/coffee.jpg',
        );
        expect(result, equals(Uint8List.fromList(bytes)));
      });

      test('throws on non-200', () async {
        when(
          () => dio.get<List<int>>(
            any(),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<List<int>>(
            requestOptions: RequestOptions(),
            statusCode: 404,
            data: [],
          ),
        );

        expect(
          apiClient.fetchImageBytes('https://vgv.com/coffee.jpg'),
          throwsA(
            isA<CoffeeApiException>().having(
              (e) => e.message,
              'message',
              contains('Unexpected status'),
            ),
          ),
        );
      });

      test('wraps DioException into CoffeeApiException', () async {
        when(
          () => dio.get<List<int>>(
            any(),
            options: any(named: 'options'),
          ),
        ).thenThrow(
          DioException(
            requestOptions: RequestOptions(),
            type: DioExceptionType.connectionTimeout,
            message: 'timeout',
          ),
        );

        expect(
          apiClient.fetchImageBytes('https://vgv.com/coffee.jpg'),
          throwsA(
            isA<CoffeeApiException>().having(
              (e) => e.message,
              'message',
              contains('Network error'),
            ),
          ),
        );
      });

      test('wraps exception into CoffeeApiException', () async {
        when(
          () => dio.get<List<int>>(
            any(),
            options: any(named: 'options'),
          ),
        ).thenThrow(Exception('test exception'));

        expect(
          apiClient.fetchImageBytes('https://vgv.com/coffee.jpg'),
          throwsA(
            isA<CoffeeApiException>().having(
              (e) => e.message,
              'message',
              contains('test exception'),
            ),
          ),
        );
      });
    });

    group('CoffeeApiException', () {
      test('toString contains message', () {
        final exception = CoffeeApiException('test message');
        expect(exception.toString(), contains('test message'));
      });
    });
  });
}
