// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'ScamLens';

  @override
  String get homeTitle => 'ScamLens';

  @override
  String get homeHeadline =>
      'संदिग्ध संदेश, लिंक, स्क्रीनशॉट या QR कोड की जांच करें';

  @override
  String get homeSubtitle =>
      'डिवाइस पर जांच ऑफलाइन काम करती है। कुछ भी \"सुरक्षित\" नहीं माना जाता — हम चेतावनी के संकेत स्पष्ट रूप से बताते हैं।';

  @override
  String get verdictConfirmedThreat => 'ज्ञात खतरा';

  @override
  String get verdictHighRisk => 'उच्च जोखिम';

  @override
  String get verdictSuspicious => 'संदिग्ध';

  @override
  String get verdictLowSignals => 'कोई ज्ञात खतरा नहीं मिला';

  @override
  String get verdictUnknown => 'पता नहीं चल सका';
}
