import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/presentation/viewmodels/input_viewmodel.dart';

/// Temporary Phase 3 debug screen showing the captured [ScanInput].
///
/// Replaced by the analysis/result flow in Phase 5.
class InputDebugScreen extends ConsumerWidget {
  /// Creates an [InputDebugScreen].
  const InputDebugScreen({required this.input, super.key});

  /// Captured input to inspect.
  final ScanInput input;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inputDebugTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text('${l10n.inputDebugType}: ${input.type.name}'),
                  ),
                  Chip(
                    label: Text('${l10n.inputDebugSource}: ${input.source}'),
                  ),
                ],
              ),
              if (input.wasTruncated) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.inputTruncatedNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      input.rawText,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    ref.read(inputViewModelProvider.notifier).reset();
                    context.pop();
                  },
                  child: Text(l10n.inputDoneButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
