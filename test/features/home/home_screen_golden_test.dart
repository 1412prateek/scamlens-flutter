import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/theme/app_theme.dart';
import 'package:scamlens/features/home/presentation/home_screen.dart';

Widget _themedHome(ThemeData theme) {
  return SizedBox(
    width: 390,
    height: 844,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeScreen(),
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
