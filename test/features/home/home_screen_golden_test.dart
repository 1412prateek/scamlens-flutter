import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/result/result.dart';
import 'package:scamlens/core/theme/app_theme.dart';
import 'package:scamlens/features/home/presentation/home_screen.dart';
import 'package:scamlens/features/input/domain/repositories/input_repository.dart';
import 'package:scamlens/features/input/presentation/providers/input_providers.dart';

class _MockInputRepository extends Mock implements InputRepository {}

Widget _themedHome(ThemeData theme) {
  final repo = _MockInputRepository();
  when(repo.getInitialSharedInput).thenAnswer((_) async => const Success(null));
  when(repo.watchSharedInputs).thenAnswer((_) => const Stream.empty());

  return SizedBox(
    width: 390,
    height: 844,
    child: ProviderScope(
      overrides: [inputRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const HomeScreen(),
      ),
    ),
  );
}

Future<void> main() async {
  await goldenTest(
    'HomeScreen renders consistently in light and dark themes',
    fileName: 'home_screen',
    builder:
        () => GoldenTestGroup(
          children: [
            GoldenTestScenario(
              name: 'light',
              child: _themedHome(AppTheme.light()),
            ),
            GoldenTestScenario(
              name: 'dark',
              child: _themedHome(AppTheme.dark()),
            ),
          ],
        ),
  );
}
