import 'package:cute_cuppas/coffee/coffee_cubit.dart';
import 'package:cute_cuppas/coffee/coffee_screen.dart';
import 'package:cute_cuppas/coffee/save_image_cubit.dart';
import 'package:cute_cuppas/l10n/l10n.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:cute_cuppas/services/photo_library_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({
    required this.dio,
    this.locale,
    super.key,
  });

  final Dio dio;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    const seedBrown = Color(0xFF6F4E37);

    return MaterialApp(
      title: 'Cute Cuppas',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedBrown,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: seedBrown,
          foregroundColor: Colors.white,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedBrown,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: seedBrown,
          foregroundColor: Colors.white,
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      localeResolutionCallback: (locale, supported) {
        if (locale == null) return supported.first;
        return supported.firstWhere(
          (it) => it.languageCode == locale.languageCode,
          orElse: () => const Locale('en'),
        );
      },
      home: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final apiErrorStrings = (
            malformed: l10n.loadMalformedMessage,
            status: l10n.loadStatusMessage,
            network: l10n.loadNetworkMessage,
            unexpected: l10n.loadUnexpectedMessage,
          );
          final apiClient = CoffeeApiClient(dio, errorStrings: apiErrorStrings);
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => CoffeeCubit(
                  client: apiClient,
                  loadFailureMessage: l10n.loadFailureMessage,
                ),
              ),
              BlocProvider(
                create: (_) => SaveImageCubit(
                  service: PhotoLibraryService(
                    apiClient: apiClient,
                    errorStrings: (
                      download: l10n.saveFailureMessage,
                      save: l10n.saveFailureMessage,
                      unknown: l10n.saveFailureMessage,
                    ),
                  ),
                  saveFailureMessage: l10n.saveFailureMessage,
                ),
              ),
            ],
            child: const CoffeeScreen(),
          );
        },
      ),
    );
  }
}
