import 'package:cute_cuppas/coffee/coffee_cubit.dart';
import 'package:cute_cuppas/coffee/coffee_screen.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/pump_app.dart';

class _MockCoffeeApiClient extends Mock implements CoffeeApiClient {}

void main() {
  group('CoffeeScreen', () {
    testWidgets('shows spinner then image on successful load', (tester) async {
      final client = _MockCoffeeApiClient();
      when(
        client.getRandomImageUrl,
      ).thenAnswer((_) async => 'https://vgv.com/coffee.jpg');
      await tester.pumpApp(
        BlocProvider(
          create: (_) => CoffeeCubit(
            client: client,
            loadFailureMessage: 'Failed to load',
          ),
          child: const CoffeeScreen(),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coffeeImage')), findsOneWidget);
    });

    testWidgets('shows error and retries successfully', (tester) async {
      final client = _MockCoffeeApiClient();
      when(
        client.getRandomImageUrl,
      ).thenThrow(CoffeeApiException('sorry'));
      await tester.pumpApp(
        BlocProvider(
          create: (_) => CoffeeCubit(
            client: client,
            loadFailureMessage: 'Failed to load',
          ),
          child: const CoffeeScreen(),
        ),
      );
      await tester.pump();
      expect(find.textContaining('Failed to load'), findsOneWidget);
      expect(find.byKey(const Key('retryButton')), findsOneWidget);
      when(
        client.getRandomImageUrl,
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return 'https://vgv.com/coffee.jpg';
      });
      await tester.tap(find.byKey(const Key('retryButton')));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coffeeImage')), findsOneWidget);
    });

    group('reload button', () {
      testWidgets('loads new image when FAB is tapped', (tester) async {
        final client = _MockCoffeeApiClient();
        when(
          client.getRandomImageUrl,
        ).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return 'https://vgv.com/coffee1.jpg';
        });
        await tester.pumpApp(
          BlocProvider(
            create: (_) => CoffeeCubit(
              client: client,
              loadFailureMessage: 'Failed to load',
            ),
            child: const CoffeeScreen(),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('coffeeImage')), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);
        when(
          client.getRandomImageUrl,
        ).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return 'https://vgv.com/coffee2.jpg';
        });
        await tester.tap(find.byKey(const Key('newImageButton')));
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('coffeeImage')), findsOneWidget);
        final image = tester.widget<Image>(
          find.byKey(const Key('coffeeImage')),
        );
        expect(image.image, isA<NetworkImage>());
        final networkImage = image.image as NetworkImage;
        expect(networkImage.url, 'https://vgv.com/coffee2.jpg');
      });
    });
  });
}
