import 'dart:developer';

import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';

typedef SaveImageBytes = Future<void> Function(Uint8List bytes);
typedef LoadImageBytes = Future<Uint8List> Function(String url);

class PhotoLibraryService {
  PhotoLibraryService({
    required CoffeeApiClient apiClient,
    SaveImageBytes? saveImageBytes,
    LoadImageBytes? loadImageBytes,
  }) : saveImageBytes = saveImageBytes ?? Gal.putImageBytes,
       loadImageBytes = loadImageBytes ?? apiClient.fetchImageBytes;

  final SaveImageBytes saveImageBytes;
  final LoadImageBytes loadImageBytes;

  Future<bool> saveImageFromUrl(String url) async {
    try {
      final bytes = await loadImageBytes(url);
      await saveImageBytes(bytes);
      return true;
    } on Exception catch (exception) {
      log('saveImageFromUrl($exception, ${StackTrace.current})');
      return false;
    }
  }
}
