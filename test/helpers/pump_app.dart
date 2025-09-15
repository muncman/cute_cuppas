import 'package:cute_cuppas/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(Widget widget) {
    return pumpWidget(
      MaterialApp(
        title: 'Test Cuppas',
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        localeResolutionCallback: (locale, supported) {
          if (locale == null) return supported.first;
          return supported.firstWhere(
            (it) => it.languageCode == locale.languageCode,
            orElse: () => const Locale('en'),
          );
        },
        home: widget,
      ),
    );
  }
}
