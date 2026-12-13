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
}
