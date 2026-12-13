// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ScamLens';

  @override
  String get homeTitle => 'ScamLens';

  @override
  String get homeHeadline =>
      'Check a suspicious message, link, screenshot, or QR code';

  @override
  String get homeSubtitle =>
      'On-device checks work offline. Nothing is marked \"safe\" — we explain warning signs clearly.';

  @override
  String get verdictConfirmedThreat => 'Known threat';

  @override
  String get verdictHighRisk => 'High risk';

  @override
  String get verdictSuspicious => 'Suspicious';

  @override
  String get verdictLowSignals => 'No known threats found';

  @override
  String get verdictUnknown => 'Couldn\'t tell';

  @override
  String get actionPaste => 'Paste message or link';

  @override
  String get actionScanScreenshot => 'Scan screenshot';

  @override
  String get actionScanQr => 'Scan QR code';

  @override
  String get qrScannerTitle => 'Scan QR code';

  @override
  String get qrTorchTooltip => 'Toggle flashlight';

  @override
  String get qrGalleryTooltip => 'Pick QR from gallery';

  @override
  String get qrRationale =>
      'Camera is used only to read QR codes. ScamLens never opens scanned links automatically.';

  @override
  String get qrPermissionDenied =>
      'Camera permission was denied. You can still pick a QR screenshot from your gallery.';

  @override
  String get qrCameraError =>
      'Unable to start camera. Try picking a QR image from your gallery.';

  @override
  String get inputDebugTitle => 'Extracted input (Phase 3)';

  @override
  String get inputDebugType => 'Type';

  @override
  String get inputDebugSource => 'Source';

  @override
  String get inputTruncatedNotice => 'Input was trimmed to 5,000 characters.';

  @override
  String get inputDoneButton => 'Back to Home';

  @override
  String get errorClipboardEmpty =>
      'Clipboard is empty. Copy a suspicious message or link first.';

  @override
  String get errorOcrNoText => 'No readable text found in this image.';

  @override
  String get errorQrNotFound => 'No QR code found in this image.';

  @override
  String get errorInputGeneric =>
      'Could not read this input. Please try again.';
}
