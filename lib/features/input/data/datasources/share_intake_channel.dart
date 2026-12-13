import 'package:flutter/services.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';

/// Typed Dart wrapper over the Android Kotlin `ShareIntakePlugin` channels.
class ShareIntakeChannel {
  /// Creates a [ShareIntakeChannel].
  const ShareIntakeChannel({
    MethodChannel methodChannel = const MethodChannel('scamlens/share_methods'),
    EventChannel eventChannel = const EventChannel('scamlens/share'),
  }) : _methodChannel = methodChannel,
       _eventChannel = eventChannel;

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  /// Returns a cold-start shared payload if the app was launched via share.
  Future<ScanInput?> getInitialShare() async {
    final raw = await _methodChannel.invokeMethod<Map<Object?, Object?>>(
      'getInitialShare',
    );
    if (raw == null) return null;
    return parsePayload(raw);
  }

  /// Clears temporary shared images cached by the native plugin.
  Future<void> clearShareCache() async {
    await _methodChannel.invokeMethod<void>('clearShareCache');
  }

  /// Stream of live share payloads while the app is running.
  Stream<ScanInput> watchShares() {
    return _eventChannel
        .receiveBroadcastStream()
        .where((event) => event is Map<Object?, Object?>)
        .map((event) => parsePayload(event! as Map<Object?, Object?>))
        .where((input) => input != null)
        .cast<ScanInput>();
  }

  /// Converts a raw platform map into a [ScanInput], or `null` if empty.
  static ScanInput? parsePayload(Map<Object?, Object?> raw) {
    final rawType = raw['type'] as String? ?? 'text';
    final text = (raw['text'] as String? ?? '').trim();
    final source = raw['source'] as String? ?? 'share_sheet';
    final imagePathsRaw = raw['imagePaths'] as List<Object?>? ?? const [];
    final imagePath = imagePathsRaw.whereType<String>().firstOrNull;

    if (text.isEmpty && imagePath == null) {
      return null;
    }

    final type = switch (rawType) {
      'image' => ScanInputType.image,
      _ => _looksLikeSingleUrl(text) ? ScanInputType.url : ScanInputType.text,
    };

    return ScanInput(
      type: type,
      rawText: text,
      imagePath: imagePath,
      source: source,
      receivedAt: DateTime.now(),
    );
  }

  static bool _looksLikeSingleUrl(String text) {
    if (text.isEmpty || text.contains(RegExp(r'\s'))) return false;
    final lower = text.toLowerCase();
    return lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('upi://');
  }
}
