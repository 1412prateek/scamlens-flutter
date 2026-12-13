import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scamlens/core/l10n/app_localizations.dart';
import 'package:scamlens/core/routing/app_router.dart';
import 'package:scamlens/core/theme/verdict_colors.dart';
import 'package:scamlens/features/input/presentation/viewmodels/input_viewmodel.dart';

/// Home screen with user-initiated input actions (Paste, Screenshot OCR, QR).
class HomeScreen extends ConsumerWidget {
  /// Creates a [HomeScreen].
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final verdictColors = theme.extension<VerdictColors>()!;
    final inputState = ref.watch(inputViewModelProvider);
    final isLoading = inputState is InputLoading;

    ref.listen<InputState>(inputViewModelProvider, (previous, next) {
      if (next is InputReady) {
        unawaited(context.push(AppRoutes.inputDebug, extra: next.input));
      } else if (next is InputError) {
        final message = _localizedError(l10n, next.code);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        ref.read(inputViewModelProvider.notifier).reset();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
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
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed:
                      isLoading
                          ? null
                          : () =>
                              ref
                                  .read(inputViewModelProvider.notifier)
                                  .pasteFromClipboard(),
                  icon: const Icon(Icons.content_paste_rounded),
                  label: Text(l10n.actionPaste),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.tonalIcon(
                  onPressed:
                      isLoading
                          ? null
                          : () =>
                              ref
                                  .read(inputViewModelProvider.notifier)
                                  .pickScreenshot(),
                  icon: const Icon(Icons.image_search_rounded),
                  label: Text(l10n.actionScanScreenshot),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () async {
                          final result = await context.push<String>(
                            AppRoutes.qrScanner,
                          );
                          if (result == null || !context.mounted) return;
                          final notifier =
                              ref.read(inputViewModelProvider.notifier);
                          if (result == '__gallery__') {
                            await notifier.pickQrFromGallery();
                          } else {
                            await notifier.acceptQrPayload(result);
                          }
                        },
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: Text(l10n.actionScanQr),
                ),
              ),
              if (isLoading) ...[
                const SizedBox(height: 24),
                const Center(child: CircularProgressIndicator()),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _localizedError(AppLocalizations l10n, String code) => switch (code) {
    'clipboard_empty' => l10n.errorClipboardEmpty,
    'ocr_no_text' => l10n.errorOcrNoText,
    'qr_not_found' => l10n.errorQrNotFound,
    _ => l10n.errorInputGeneric,
  };
}
