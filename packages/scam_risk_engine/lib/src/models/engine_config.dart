import 'package:meta/meta.dart';
import 'package:scam_risk_engine/src/data/default_engine_data.dart';

/// Configurable lists and thresholds for the risk engine.
@immutable
class EngineConfig {
  /// Creates an [EngineConfig].
  const EngineConfig({
    this.urlShorteners = DefaultEngineData.urlShorteners,
    this.highAbuseTlds = DefaultEngineData.highAbuseTlds,
    this.credentialPathWords = DefaultEngineData.credentialPathWords,
    this.messagingInviteHosts = DefaultEngineData.messagingInviteHosts,
    this.brands = DefaultEngineData.brands,
  });

  /// Known URL shortener domains (`U01`).
  final Set<String> urlShorteners;

  /// High-abuse TLDs (`U06`).
  final Set<String> highAbuseTlds;

  /// Credential/verification keywords in host/path (`U10`).
  final List<String> credentialPathWords;

  /// Messaging invite hosts (`U13`).
  final Set<String> messagingInviteHosts;

  /// Brand allowlist and keyword entries (`U08`, `U11`, `I02`).
  final List<BrandEntry> brands;
}
