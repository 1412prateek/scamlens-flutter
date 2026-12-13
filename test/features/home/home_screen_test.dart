import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/theme/app_theme.dart';
import 'package:scamlens/features/home/presentation/home_screen.dart';

Widget _buildTestApp({Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const HomeScreen(),
  );
}

void main() {
  testWidgets('HomeScreen renders English copy', (tester) async {
    await tester.pumpWidget(_buildTestApp());

    expect(find.text('ScamLens'), findsOneWidget);
    expect(
      find.text('Check a suspicious message, link, screenshot, or QR code'),
      findsOneWidget,
    );
  });

  testWidgets('HomeScreen renders Hindi copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(locale: const Locale('hi')));

    expect(find.text('ScamLens'), findsOneWidget);
    expect(
      find.text('संदिग्ध संदेश, लिंक, स्क्रीनशॉट या QR कोड की जांच करें'),
      findsOneWidget,
    );
  });
}
