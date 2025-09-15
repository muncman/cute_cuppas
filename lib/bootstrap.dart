import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    log('onChange(${bloc.runtimeType}, $change)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('onError(${bloc.runtimeType}, $error, $stackTrace)');
    super.onError(bloc, error, stackTrace);
  }
}

Future<void> bootstrap(
  FutureOr<Widget> Function({required CoffeeApiClient apiClient}) builder,
) async {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  Future<CoffeeApiClient> setupApiClient() async {
    Bloc.observer = const AppBlocObserver();
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ),
    );
    return CoffeeApiClient(dio);
  }

  await runZonedGuarded(
    () async {
      final apiClient = await setupApiClient();
      runApp(await builder(apiClient: apiClient));
    },
    (error, stackTrace) =>
        log('Bootstrap Error: $error', stackTrace: stackTrace),
  );
}
