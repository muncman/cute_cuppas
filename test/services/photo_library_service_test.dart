import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:cute_cuppas/services/photo_library_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSaveImageBytes extends Mock {
  Future<void> call(Uint8List bytes);
}

class _MockCoffeeApiClient extends Mock implements CoffeeApiClient {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PhotoLibraryService', () {
    late _MockSaveImageBytes mockSaveImageBytes;
    late PhotoLibraryService service;
    late _MockCoffeeApiClient mockApiClient;

    setUpAll(() {
      registerFallbackValue(Uint8List.fromList([0, 0, 0, 0]));
      registerFallbackValue('https://vgv.com/coffee.png');
    });

    setUp(() {
      mockSaveImageBytes = _MockSaveImageBytes();
      mockApiClient = _MockCoffeeApiClient();
    });

    test('saveImageFromUrl returns SaveSuccess on success', () async {
      const testUrl = 'https://vgv.com/coffee.png';
      final testBytes = Uint8List.fromList([1, 2, 3, 4]);

      when(() => mockSaveImageBytes(any())).thenAnswer((_) async {});

      when(
        () => mockApiClient.fetchImageBytes(any()),
      ).thenAnswer((_) async => testBytes);

      service = PhotoLibraryService(
        apiClient: mockApiClient,
        errorStrings: (
          download: '',
          save: '',
          unknown: '',
        ),
        saveImageBytes: mockSaveImageBytes.call,
      );

      final result = await service.saveImageFromUrl(testUrl);
      expect(result, isA<SaveSuccess>());
      verify(() => mockSaveImageBytes(testBytes)).called(1);
      verify(() => mockApiClient.fetchImageBytes(testUrl)).called(1);
    });

    test(
      'saveImageFromUrl returns SaveFailure for failed download',
      () async {
        const testUrl = 'https://vgv.com/coffee.png';

        when(
          () => mockApiClient.fetchImageBytes(any()),
        ).thenThrow(CoffeeApiException('api fail'));

        service = PhotoLibraryService(
          apiClient: mockApiClient,
          errorStrings: (
            download: 'Download failed.',
            save: 'Save failed.',
            unknown: 'Unexpected error.',
          ),
          saveImageBytes: mockSaveImageBytes.call,
        );

        final result = await service.saveImageFromUrl(testUrl);
        expect(result, isA<SaveFailure>());
        expect((result as SaveFailure).message, contains('Download failed.'));
        verifyNever(() => mockSaveImageBytes(any()));
        verify(() => mockApiClient.fetchImageBytes(testUrl)).called(1);
      },
    );

    test('saveImageFromUrl returns SaveFailure for failed save', () async {
      const testUrl = 'https://vgv.com/coffee.png';

      when(
        () => mockApiClient.fetchImageBytes(any()),
      ).thenThrow(PlatformException(code: 'fail'));

      service = PhotoLibraryService(
        apiClient: mockApiClient,
        errorStrings: (
          download: 'Download failed.',
          save: 'Save failed.',
          unknown: 'Unexpected error.',
        ),
        saveImageBytes: mockSaveImageBytes.call,
      );

      final result = await service.saveImageFromUrl(testUrl);
      expect(result, isA<SaveFailure>());
      expect((result as SaveFailure).message, contains('Save failed.'));
      verifyNever(() => mockSaveImageBytes(any()));
      verify(() => mockApiClient.fetchImageBytes(testUrl)).called(1);
    });

    test('saveImageFromUrl returns SaveFailure on unknown exception', () async {
      const testUrl = 'https://vgv.com/coffee.png';

      when(
        () => mockApiClient.fetchImageBytes(any()),
      ).thenThrow(Exception('Error'));

      service = PhotoLibraryService(
        apiClient: mockApiClient,
        errorStrings: (
          download: 'Download failed.',
          save: 'Save failed.',
          unknown: 'Unexpected error.',
        ),
        saveImageBytes: mockSaveImageBytes.call,
      );

      final result = await service.saveImageFromUrl(testUrl);
      expect(result, isA<SaveFailure>());
      expect((result as SaveFailure).message, contains('Unexpected error.'));
      verifyNever(() => mockSaveImageBytes(any()));
      verify(() => mockApiClient.fetchImageBytes(testUrl)).called(1);
    });
  });
}
