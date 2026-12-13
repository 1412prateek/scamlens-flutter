import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scamlens/core/config/app_config.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/logging/app_logger.dart';
import 'package:scamlens/core/routing/app_router.dart';
import 'package:scamlens/core/theme/app_theme.dart';

/// Shared application bootstrapper for dev and prod entrypoints.
Future<void> bootstrap({required AppEnvironment fallbackEnvironment}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment(
    fallbackEnvironment: fallbackEnvironment,
  );
  final logger = AppLogger(isRelease: kReleaseMode)
    ..info('Bootstrapping ScamLens (${config.environment.name})');

  runApp(ProviderScope(child: ScamLensApp(config: config, logger: logger)));
}

/// Root ScamLens application widget.
class ScamLensApp extends StatefulWidget {
  /// Creates [ScamLensApp].
  const ScamLensApp({required this.config, required this.logger, super.key});

  /// Active build configuration.
  final AppConfig config;

  /// Application logger.
  final AppLogger logger;

  @override
  State<ScamLensApp> createState() => _ScamLensAppState();
}

class _ScamLensAppState extends State<ScamLensApp> {
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: widget.config.isDev,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: _router,
    );
  }
}
