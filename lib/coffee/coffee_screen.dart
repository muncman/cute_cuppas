import 'package:cute_cuppas/coffee/coffee_cubit.dart';
import 'package:cute_cuppas/coffee/save_image_cubit.dart';
import 'package:cute_cuppas/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoffeeScreen extends StatelessWidget {
  const CoffeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<SaveImageCubit, SaveImageState>(
      listener: (context, saveState) {
        if (saveState.success ?? false) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.saveSuccessMessage),
              duration: const Duration(seconds: 1),
            ),
          );
        } else if (saveState.success == false) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.saveFailureMessage),
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: BlocBuilder<CoffeeCubit, CoffeeState>(
        builder: (context, state) {
          Widget body;
          if (state.loading) {
            body = const Center(child: CircularProgressIndicator());
          } else if (state.error != null) {
            body = Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.error ?? l10n.loadFailureMessage,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    key: const Key('retryButton'),
                    onPressed: () => context.read<CoffeeCubit>().load(),
                    child: Text(l10n.retryLoadButtonTitle),
                  ),
                ],
              ),
            );
          } else if (!state.loading && state.url != null) {
            body = Center(
              child: Semantics(
                label: l10n.coffeeImageSemanticsLabel,
                child: Image.network(
                  state.url!,
                  key: const Key('coffeeImage'),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.local_cafe, size: 64),
                ),
              ),
            );
          } else {
            body = const SizedBox.shrink();
            assert(false, 'CoffeeScreen does not support state $state');
          }
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.coffeeAppBarTitle),
              actions: [
                if (state.url != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextButton(
                      key: const Key('saveButton'),
                      onPressed: () {
                        context.read<SaveImageCubit>().save(state.url!);
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(
                          context,
                        ).colorScheme.onSecondaryContainer,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.secondaryContainer,
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      child: Text(l10n.cuteButtonTitle),
                    ),
                  ),
              ],
            ),
            body: body,
            floatingActionButton: (state.url != null)
                ? FloatingActionButton(
                    key: const Key('newImageButton'),
                    onPressed: () => context.read<CoffeeCubit>().load(),
                    tooltip: l10n.newImageButtonTitle,
                    child: const Icon(Icons.refresh),
                  )
                : null,
          );
        },
      ),
    );
  }
}
