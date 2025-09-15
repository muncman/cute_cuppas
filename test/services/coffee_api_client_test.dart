import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  group('CoffeeApiClient', () {
    late Dio dio;
    late CoffeeApiClient client;

    setUp(() {
      dio = _MockDio();
      client = CoffeeApiClient(dio);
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

      final url = await client.getRandomImageUrl();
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

      expect(client.getRandomImageUrl(), throwsA(isA<CoffeeApiException>()));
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

      expect(client.getRandomImageUrl(), throwsA(isA<CoffeeApiException>()));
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

      expect(client.getRandomImageUrl(), throwsA(isA<CoffeeApiException>()));
    });

    test('wraps exception into CoffeeApiException', () async {
      when(
        () => dio.get<Map<String, dynamic>>(
          any(),
          options: any(named: 'options'),
        ),
      ).thenThrow(Exception('test fail'));

      expect(
        client.getRandomImageUrl(),
        throwsA(
          isA<CoffeeApiException>().having(
            (e) => e.message,
            'message',
            contains('test fail'),
          ),
        ),
      );
    });

    group('CoffeeApiException', () {
      test('toString contains message', () {
        final exception = CoffeeApiException('test message');
        expect(exception.toString(), contains('test message'));
      });
    });
  });
}
