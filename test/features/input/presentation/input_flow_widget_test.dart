import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/core/routing/app_router.dart';
import 'package:scamlens/core/theme/app_theme.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';
import 'package:scamlens/features/input/presentation/providers/input_providers.dart';

class _MockInputRepository extends Mock implements InputRepository {}

void main() {
  testWidgets('Tapping Paste opens InputDebugScreen with pasted text', (
    tester,
  ) async {
    final repo = _MockInputRepository();
    when(
      repo.getInitialSharedInput,
    ).thenAnswer((_) async => const Success(null));
    when(repo.watchSharedInputs).thenAnswer((_) => const Stream.empty());
    when(repo.pasteFromClipboard).thenAnswer(
      (_) async => Success(
        ScanInput(
          type: ScanInputType.url,
          rawText: 'https://sbi-kyc.xyz',
          source: 'paste',
          receivedAt: DateTime(2026),
        ),
      ),
    );

    final router = createAppRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [inputRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

    await tester.tap(find.text('Paste message or link'));
    await tester.pumpAndSettle();

    expect(find.text('Extracted input (Phase 3)'), findsOneWidget);
    expect(find.text('https://sbi-kyc.xyz'), findsOneWidget);
  });
}
