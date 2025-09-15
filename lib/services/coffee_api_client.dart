import 'dart:typed_data';
import 'package:dio/dio.dart';

class CoffeeApiException implements Exception {
  CoffeeApiException(this.message);
  final String message;

  @override
  String toString() => 'CoffeeApiException: $message';
}

class CoffeeApiClient {
  CoffeeApiClient(this._dio);

  final Dio _dio;

  static const _baseUrl = 'https://coffee.alexflipnote.dev';

  Future<String> getRandomImageUrl() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '$_baseUrl/random.json',
        options: Options(responseType: ResponseType.json),
      );

      if (response.statusCode == 200 && response.data != null) {
        final file = response.data!['file'] as String?;
        if (file == null || file.isEmpty) {
          throw CoffeeApiException('Malformed response: missing "file".');
        }
        return file;
      }

      throw CoffeeApiException('Unexpected status: ${response.statusCode}.');
    } on DioException catch (dioException) {
      throw CoffeeApiException(dioException.message ?? 'Network error.');
    } on CoffeeApiException {
      rethrow;
    } catch (exception) {
      throw CoffeeApiException('Unknown error: $exception');
    }
  }

  Future<Uint8List> fetchImageBytes(String url) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode == 200 && response.data != null) {
        return Uint8List.fromList(response.data!);
      }
      throw CoffeeApiException(
        'Failed to fetch image bytes: ${response.statusCode}',
      );
    } on DioException catch (dioException) {
      throw CoffeeApiException(dioException.message ?? 'Network error.');
    } catch (exception) {
      throw CoffeeApiException('Unknown error: $exception');
    }
  }
}
