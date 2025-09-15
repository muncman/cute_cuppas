import 'package:cute_cuppas/l10n/l10n.dart';
import 'package:cute_cuppas/network/coffee_api_client.dart';
import 'package:flutter/material.dart';

class CoffeeScreen extends StatefulWidget {
  const CoffeeScreen({required this.client, super.key});

  final CoffeeApiClient client;

  @override
  State<CoffeeScreen> createState() => _CoffeeScreenState();
}

class _CoffeeScreenState extends State<CoffeeScreen> {
  String? _url;
  String? _error;
  bool _loading = true;
  bool _didLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didLoad) {
      _didLoad = true;
      _load();
    }
  }

  Future<void> _load() async {
    final l10n = context.l10n;

    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final url = await widget.client.getRandomImageUrl();
      if (!mounted) return;
      setState(() {
        _url = url;
        _loading = false;
      });
    } on Exception catch (_) {
      if (!mounted) return;
      setState(() {
        _error = l10n.loadFailureMessage;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget body;

    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error ?? l10n.loadFailureMessage,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              key: const Key('retryButton'),
              onPressed: _load,
              child: Text(l10n.retryLoadButtonTitle),
            ),
          ],
        ),
      );
    } else if (_url != null) {
      body = Center(
        child: Semantics(
          label: 'coffee-image',
          child: Image.network(
            _url!,
            key: const Key('coffeeImage'),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(Icons.local_cafe, size: 64),
          ),
        ),
      );
    } else {
      body = const SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.coffeeAppBarTitle)),
      body: body,
    );
  }
}
