// We want defaulted values explicitly inside expectations here
// ignore_for_file: avoid_redundant_argument_values

import 'package:cute_cuppas/coffee/save_image_cubit.dart';
import 'package:cute_cuppas/services/photo_library_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockPhotoLibraryService implements PhotoLibraryService {
  _MockPhotoLibraryService({required this.result});

  SaveResult result;

  @override
  Future<SaveResult> saveImageFromUrl(String url) async {
    return result;
  }

  @override
  LoadImageBytes get loadImageBytes => throw UnimplementedError();

  @override
  SaveImageBytes get saveImageBytes => throw UnimplementedError();

  @override
  PhotoLibraryErrorStrings get errorStrings => throw UnimplementedError();
}

void main() {
  group('SaveImageCubit', () {
    const failureMessage = 'Failed to save image';

    test('emits [saving: true, success: true] when save succeeds', () async {
      final service = _MockPhotoLibraryService(result: SaveSuccess());
      final cubit = SaveImageCubit(
        service: service,
        saveFailureMessage: failureMessage,
      );
      final expectation = expectLater(
        cubit.stream,
        emitsInOrder([
          const SaveImageState(saving: true),
          const SaveImageState(saving: false, success: true),
        ]),
      );
      await cubit.save('http://vgv.com/image.jpg');
      await Future.wait([expectation, cubit.close()]);
    });

    test(
      'emits [saving: true, success: false, error] when save fails',
      () async {
        final service = _MockPhotoLibraryService(
          result: SaveFailure(failureMessage),
        );
        final cubit = SaveImageCubit(
          service: service,
          saveFailureMessage: failureMessage,
        );
        final expectation = expectLater(
          cubit.stream,
          emitsInOrder([
            const SaveImageState(saving: true),
            const SaveImageState(
              saving: false,
              success: false,
              error: failureMessage,
            ),
          ]),
        );
        await cubit.save('http://vgv.com/image.jpg');
        await Future.wait([expectation, cubit.close()]);
      },
    );

    group('SaveImageState.copyWith', () {
      test('returns new state with passed-in values', () {
        const original = SaveImageState(
          saving: false,
          success: false,
          error: 'foo',
        );
        final updated = original.copyWith(
          saving: true,
          success: true,
          error: 'bar',
        );
        expect(updated.saving, true);
        expect(updated.success, true);
        expect(updated.error, 'bar');
      });

      test('returns state with pre-existing values when all args are null', () {
        const original = SaveImageState(
          saving: false,
          success: false,
          error: 'foo',
        );
        final updated = original.copyWith();
        expect(updated.saving, false);
        expect(updated.success, false);
        expect(updated.error, 'foo');
      });
    });
  });
}
