import 'package:flutter/foundation.dart';

/// Build-time environment flavor.
enum AppEnvironment {
  /// Development flavor (`com.rcc.scamlens.dev`).
  dev,

  /// Production flavor (`com.rcc.scamlens`).
  prod,
}

/// Public build-time configuration sourced from `--dart-define`.
///
/// Safe dev defaults are used when `--dart-define` flags are omitted so local
/// builds and CI checks pass without secrets.
@immutable
class AppConfig {
  /// Creates an [AppConfig].
  const AppConfig({
    required this.environment,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
  });

  /// Reads configuration from compile-time `--dart-define` values.
  factory AppConfig.fromEnvironment({AppEnvironment? fallbackEnvironment}) {
    const rawEnv = String.fromEnvironment('ENV');
    final environment = switch (rawEnv) {
      'prod' => AppEnvironment.prod,
      'dev' => AppEnvironment.dev,
      _ => fallbackEnvironment ?? AppEnvironment.dev,
    };

    return AppConfig(
      environment: environment,
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  /// Active build flavor.
  final AppEnvironment environment;

  /// Public Supabase project URL (empty when running offline/without config).
  final String supabaseUrl;

  /// Public Supabase anon key (empty when running offline/without config).
  final String supabaseAnonKey;

  /// Whether Supabase public config has been provided.
  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Whether this build is running in development mode.
  bool get isDev => environment == AppEnvironment.dev;
}
