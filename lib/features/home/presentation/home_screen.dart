import 'package:flutter/material.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/theme/verdict_colors.dart';

/// Placeholder Home screen for Phase 1 Foundation.
class HomeScreen extends StatelessWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final verdictColors = theme.extension<VerdictColors>()!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                verdictColors.lowSignals.icon,
                size: 40,
                color: verdictColors.lowSignals.color,
              ),
              const SizedBox(height: 16),
              Text(l10n.homeHeadline, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                l10n.homeSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
