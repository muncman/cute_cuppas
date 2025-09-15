import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

typedef SaveImageBytes = Future<void> Function(Uint8List bytes);
typedef LoadImageBytes = Future<Uint8List> Function(String url);
typedef PhotoLibraryErrorStrings = ({
  String download,
  String save,
  String unknown,
});

sealed class SaveResult {}

class SaveSuccess extends SaveResult {}

class SaveFailure extends SaveResult {
  SaveFailure(this.message);
  final String message;
}

class PhotoLibraryService {
  PhotoLibraryService({
    required CoffeeApiClient apiClient,
    required this.errorStrings,
    SaveImageBytes? saveImageBytes,
    LoadImageBytes? loadImageBytes,
  }) : saveImageBytes = saveImageBytes ?? Gal.putImageBytes,
       loadImageBytes = loadImageBytes ?? apiClient.fetchImageBytes;

  final SaveImageBytes saveImageBytes;
  final LoadImageBytes loadImageBytes;
  final PhotoLibraryErrorStrings errorStrings;

  Future<SaveResult> saveImageFromUrl(String url) async {
    try {
      final bytes = await loadImageBytes(url);
      await saveImageBytes(bytes);
      return SaveSuccess();
    } on CoffeeApiException catch (e) {
      return SaveFailure('${errorStrings.download}: ${e.message}');
    } on PlatformException catch (e) {
      return SaveFailure('${errorStrings.save}: ${e.message}');
    } on Exception catch (e) {
      return SaveFailure('${errorStrings.unknown}: $e}');
    }
  }
}
