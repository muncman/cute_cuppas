import 'dart:async';

import 'package:cute_cuppas/coffee/coffee_screen.dart';
import 'package:cute_cuppas/coffee/save_image_cubit.dart';
import 'package:cute_cuppas/services/coffee_api_client.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/pump_app.dart';

class _MockCoffeeApiClient extends Mock implements CoffeeApiClient {}

class _MockSaveImageCubit extends Mock implements SaveImageCubit {}

void main() {
  group('CoffeeScreen', () {
    testWidgets('shows spinner then image on successful load', (tester) async {
      final apiClient = _MockCoffeeApiClient();
      final saveCubit = _MockSaveImageCubit();

      when(() => saveCubit.state).thenReturn(const SaveImageState());

      when(
        () => saveCubit.stream,
      ).thenAnswer((_) => const Stream<SaveImageState>.empty());

      when(
        apiClient.getRandomImageUrl,
      ).thenAnswer((_) async => 'https://vgv.com/coffee.jpg');

      await tester.pumpApp(
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => createTestCoffeeCubit(apiClient: apiClient),
            ),
            BlocProvider<SaveImageCubit>.value(value: saveCubit),
          ],
          child: const CoffeeScreen(),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coffeeImage')), findsOneWidget);
      expect(find.byKey(const Key('newImageButton')), findsOneWidget);
      expect(find.byKey(const Key('cuteButton')), findsOneWidget);
    });

    testWidgets('shows error and retries successfully', (tester) async {
      final apiClient = _MockCoffeeApiClient();
      final saveCubit = _MockSaveImageCubit();

      when(() => saveCubit.state).thenReturn(const SaveImageState());

      when(
        () => saveCubit.stream,
      ).thenAnswer((_) => const Stream<SaveImageState>.empty());

      when(
        apiClient.getRandomImageUrl,
      ).thenThrow(CoffeeApiException('sorry'));

      await tester.pumpApp(
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => createTestCoffeeCubit(apiClient: apiClient),
            ),
            BlocProvider<SaveImageCubit>.value(value: saveCubit),
          ],
          child: const CoffeeScreen(),
        ),
      );

      await tester.pump();
      expect(
        find.textContaining(coffeeApiClientFailureMessage),
        findsOneWidget,
      );
      expect(find.byKey(const Key('retryButton')), findsOneWidget);

      when(
        apiClient.getRandomImageUrl,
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

    testWidgets('shows success snackbar when Cute! button is tapped', (
      tester,
    ) async {
      final apiClient = _MockCoffeeApiClient();
      final saveCubit = _MockSaveImageCubit();

      when(() => saveCubit.state).thenReturn(const SaveImageState());

      final controller = StreamController<SaveImageState>.broadcast();
      addTearDown(controller.close);

      when(() => saveCubit.stream).thenAnswer((_) => controller.stream);

      when(() => saveCubit.save(any<String>())).thenAnswer((_) async {});

      when(
        apiClient.getRandomImageUrl,
      ).thenAnswer((_) async => 'https://vgv.com/coffee.jpg');

      await tester.pumpApp(
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => createTestCoffeeCubit(apiClient: apiClient),
            ),
            BlocProvider<SaveImageCubit>.value(value: saveCubit),
          ],
          child: const CoffeeScreen(),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cuteButton')), findsOneWidget);
      await tester.tap(find.byKey(const Key('cuteButton')));
      controller.add(const SaveImageState(success: true));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('Saved'), findsOneWidget);
    });

    testWidgets(
      'shows failure snackbar when Cute! button is tapped and save fails',
      (
        tester,
      ) async {
        final apiClient = _MockCoffeeApiClient();
        final saveCubit = _MockSaveImageCubit();

        when(() => saveCubit.state).thenReturn(const SaveImageState());

        final controller = StreamController<SaveImageState>.broadcast();
        addTearDown(controller.close);

        when(() => saveCubit.stream).thenAnswer((_) => controller.stream);

        when(() => saveCubit.save(any<String>())).thenAnswer((_) async {});

        when(
          apiClient.getRandomImageUrl,
        ).thenAnswer((_) async => 'https://vgv.com/coffee.jpg');

        await tester.pumpApp(
          MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => createTestCoffeeCubit(apiClient: apiClient),
              ),
              BlocProvider<SaveImageCubit>.value(value: saveCubit),
            ],
            child: const CoffeeScreen(),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byKey(const Key('cuteButton')), findsOneWidget);
        await tester.tap(find.byKey(const Key('cuteButton')));
        controller.add(const SaveImageState(success: false));
        await tester.pumpAndSettle();
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.textContaining('Failed'), findsOneWidget);
      },
    );

    group('reload button', () {
      testWidgets('loads new image when FAB is tapped', (tester) async {
        final apiClient = _MockCoffeeApiClient();
        final saveCubit = _MockSaveImageCubit();

        when(() => saveCubit.state).thenReturn(const SaveImageState());

        when(
          () => saveCubit.stream,
        ).thenAnswer((_) => const Stream<SaveImageState>.empty());

        when(apiClient.getRandomImageUrl).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 100));
          return 'https://vgv.com/coffee1.jpg';
        });

        await tester.pumpApp(
          MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => createTestCoffeeCubit(apiClient: apiClient),
              ),
              BlocProvider<SaveImageCubit>.value(value: saveCubit),
            ],
            child: const CoffeeScreen(),
          ),
        );

        await tester.pumpAndSettle();
        expect(find.byKey(const Key('coffeeImage')), findsOneWidget);
        expect(find.byType(FloatingActionButton), findsOneWidget);

        when(apiClient.getRandomImageUrl).thenAnswer((_) async {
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
