import 'package:meta/meta.dart';

/// Status of an online reputation lookup.
enum ReputationStatus {
  /// At least one reputable threat feed or Safe Browsing matched.
  threatFound,

  /// Lookup succeeded and no threat feeds matched (not a guarantee of safety).
  noneFound,

  /// Offline, timed out, or backend unavailable.
  unavailable,
}

/// Optional server-side reputation & redirect metadata merged into scoring.
@immutable
class Reputation {
  /// Creates a [Reputation].
  const Reputation({
    required this.status,
    this.matchedSources = const <String>[],
    this.domainAgeDays,
    this.redirectHops = 0,
    this.crossesRegistrableDomains = false,
  });

  /// Overall lookup status.
  final ReputationStatus status;

  /// Names of feeds that matched (e.g. `openphish`, `urlhaus`).
  final List<String> matchedSources;

  /// Minimum domain age in days if RDAP returned one.
  final int? domainAgeDays;

  /// Number of HTTP redirects observed server-side.
  final int redirectHops;

  /// Whether the redirect chain crossed registrable domains.
  final bool crossesRegistrableDomains;
}
