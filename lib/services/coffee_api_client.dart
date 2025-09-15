import 'dart:typed_data';
import 'package:dio/dio.dart';

typedef CoffeeApiErrorStrings = ({
  String malformed,
  String status,
  String network,
  String unexpected,
});

class CoffeeApiException implements Exception {
  CoffeeApiException(this.message);
  final String message;

  @override
  String toString() => 'CoffeeApiException: $message';
}

class CoffeeApiClient {
  CoffeeApiClient(this._dio, {required this.errorStrings});

  final Dio _dio;
  final CoffeeApiErrorStrings errorStrings;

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
          throw CoffeeApiException(errorStrings.malformed);
        }
        return file;
      }

      throw CoffeeApiException(
        '${errorStrings.status}: ${response.statusCode}.',
      );
    } on DioException catch (e) {
      throw CoffeeApiException('${errorStrings.network} ${e.message ?? ''}');
    } on CoffeeApiException {
      rethrow;
    } catch (e) {
      throw CoffeeApiException('${errorStrings.unexpected}: $e');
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
        '${errorStrings.status}: ${response.statusCode}',
      );
    } on DioException catch (e) {
      throw CoffeeApiException('${errorStrings.network} ${e.message ?? ''}');
    } catch (e) {
      throw CoffeeApiException('${errorStrings.unexpected}: $e');
    }
  }
}
