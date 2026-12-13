import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/core/theme/app_theme.dart';
import 'package:scamlens/features/home/presentation/home_screen.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';
import 'package:scamlens/features/input/presentation/providers/input_providers.dart';

class _MockInputRepository extends Mock implements InputRepository {}

Widget _buildTestApp({Locale locale = const Locale('en')}) {
  final repo = _MockInputRepository();
  when(repo.getInitialSharedInput).thenAnswer((_) async => const Success(null));
  when(repo.watchSharedInputs).thenAnswer((_) => const Stream.empty());

  return ProviderScope(
    overrides: [inputRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      locale: locale,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
    ),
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
    expect(find.text('Paste message or link'), findsOneWidget);
    expect(find.text('Scan screenshot'), findsOneWidget);
    expect(find.text('Scan QR code'), findsOneWidget);
  });

  testWidgets('HomeScreen renders Hindi copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(locale: const Locale('hi')));

    expect(find.text('ScamLens'), findsOneWidget);
    expect(
      find.text('संदिग्ध संदेश, लिंक, स्क्रीनशॉट या QR कोड की जांच करें'),
      findsOneWidget,
    );
    expect(find.text('संदेश या लिंक पेस्ट करें'), findsOneWidget);
  });
}
