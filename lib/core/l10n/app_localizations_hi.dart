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

  @override
  String get actionPaste => 'संदेश या लिंक पेस्ट करें';

  @override
  String get actionScanScreenshot => 'स्क्रीनशॉट स्कैन करें';

  @override
  String get actionScanQr => 'QR कोड स्कैन करें';

  @override
  String get qrScannerTitle => 'QR कोड स्कैन करें';

  @override
  String get qrTorchTooltip => 'फ्लैशलाइट चालू/बंद करें';

  @override
  String get qrGalleryTooltip => 'गैलरी से QR चुनें';

  @override
  String get qrRationale =>
      'कैमरा केवल QR कोड पढ़ने के लिए उपयोग होता है। ScamLens कभी भी लिंक अपने आप नहीं खोलता।';

  @override
  String get qrPermissionDenied =>
      'कैमरा अनुमति नहीं मिली। आप अभी भी गैलरी से QR छवि चुन सकते हैं।';

  @override
  String get qrCameraError =>
      'कैमरा शुरू नहीं हो सका। गैलरी से QR छवि चुनने का प्रयास करें।';

  @override
  String get inputDebugTitle => 'निकाला गया इनपुट (चरण 3)';

  @override
  String get inputDebugType => 'प्रकार';

  @override
  String get inputDebugSource => 'स्रोत';

  @override
  String get inputTruncatedNotice =>
      'संदेश को 5,000 अक्षरों तक सीमित किया गया है।';

  @override
  String get inputDoneButton => 'होम पर वापस जाएं';

  @override
  String get errorClipboardEmpty =>
      'क्लिपबोर्ड खाली है। पहले कोई संदिग्ध संदेश या लिंक कॉपी करें।';

  @override
  String get errorOcrNoText => 'इस छवि में कोई पढ़ने योग्य टेक्स्ट नहीं मिला।';

  @override
  String get errorQrNotFound => 'इस छवि में कोई QR कोड नहीं मिला।';

  @override
  String get errorInputGeneric =>
      'यह इनपुट पढ़ा नहीं जा सका। कृपया पुनः प्रयास करें।';
}
