// Ignore for testing purposes
// ignore_for_file: prefer_const_constructors

import 'package:cute_cuppas/app/app.dart';
import 'package:cute_cuppas/coffee/coffee_screen.dart';
import 'package:cute_cuppas/l10n/gen/app_localizations.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoffeeApiClient extends Mock implements CoffeeApiClient {}

void main() {
  late MockCoffeeApiClient apiClient;

  setUp(() {
    apiClient = MockCoffeeApiClient();
    when<Future<String>>(
      () => apiClient.getRandomImageUrl(),
    ).thenAnswer((_) async => 'https://test.url/image.jpg');
  });

  group('App', () {
    testWidgets('renders CoffeeScreen', (tester) async {
      await tester.pumpWidget(App(apiClient: apiClient));
      await tester.pumpAndSettle();
      expect(find.byType(CoffeeScreen), findsOneWidget);
    });

    testWidgets(
      '''
      resolves to first supported locale when specified locale is not in the supported list
      ''',
      (
        tester,
      ) async {
        await tester.pumpWidget(
          App(apiClient: apiClient, locale: Locale('xx')),
        );
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(CoffeeScreen));
        final appLocalizations = AppLocalizations.of(context);
        expect(
          appLocalizations.localeName,
          AppLocalizations.supportedLocales.first.languageCode,
        );
      },
    );
  });
}
