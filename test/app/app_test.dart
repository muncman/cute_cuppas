// Ignore for testing purposes
// ignore_for_file: prefer_const_constructors

import 'package:cute_cuppas/app/app.dart';
import 'package:cute_cuppas/coffee/coffee_screen.dart';
import 'package:cute_cuppas/l10n/gen/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  late Dio dio;

  setUp(() {
    dio = _MockDio();

    when(
      () => dio.get<Map<String, dynamic>>(
        any(),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response<Map<String, dynamic>>(
        requestOptions: RequestOptions(),
        statusCode: 200,
        data: {'file': 'https://vgv.com/coffee.png'},
      ),
    );
  });

  group('App', () {
    testWidgets('renders CoffeeScreen', (tester) async {
      await tester.pumpWidget(App(dio: dio));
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
          App(dio: dio, locale: Locale('xx')),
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
