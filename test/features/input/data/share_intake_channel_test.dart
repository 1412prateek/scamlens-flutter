import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scamlens/features/input/data/datasources/share_intake_channel.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methodChannel = MethodChannel('scamlens/share_methods');
  const channel = ShareIntakeChannel();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, null);
  });

  group('ShareIntakeChannel', () {
    test('getInitialShare parses shared URL payload', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
            if (call.method == 'getInitialShare') {
              return <Object?, Object?>{
                'type': 'text',
                'text': 'https://sbi-kyc.xyz/login',
                'imagePaths': <Object?>[],
                'source': 'share_sheet',
              };
            }
            return null;
          });

      final input = await channel.getInitialShare();
      expect(input, isNotNull);
      expect(input!.type, ScanInputType.url);
      expect(input.rawText, 'https://sbi-kyc.xyz/login');
      expect(input.source, 'share_sheet');
    });

    test('getInitialShare returns null when nothing was shared', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (_) async => null);

      final input = await channel.getInitialShare();
      expect(input, isNull);
    });

    test('clearShareCache invokes native clearShareCache method', () async {
      var called = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (call) async {
            if (call.method == 'clearShareCache') {
              called = true;
            }
            return null;
          });

      await channel.clearShareCache();
      expect(called, isTrue);
    });

    test('parsePayload handles image share with empty text', () {
      final input = ShareIntakeChannel.parsePayload(<Object?, Object?>{
        'type': 'image',
        'text': '',
        'imagePaths': <Object?>['/data/user/0/cache/share_intake/a.jpg'],
        'source': 'share_sheet',
      });

      expect(input, isNotNull);
      expect(input!.type, ScanInputType.image);
      expect(input.imagePath, '/data/user/0/cache/share_intake/a.jpg');
    });
  });
}
