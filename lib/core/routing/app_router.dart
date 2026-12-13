import 'package:go_router/go_router.dart';
import 'package:scamlens/features/home/presentation/home_screen.dart';
import 'package:scamlens/features/input/domain/entities/scan_input.dart';
import 'package:scamlens/features/input/presentation/screens/input_debug_screen.dart';
import 'package:scamlens/features/input/presentation/screens/qr_scanner_screen.dart';

/// Route paths used across ScamLens.
abstract final class AppRoutes {
  /// Home route path.
  static const String home = '/';

  /// Live QR scanner route path.
  static const String qrScanner = '/qr';

  /// Temporary Phase 3 input inspection route path.
  static const String inputDebug = '/input-debug';
}

/// Creates the application [GoRouter].
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.qrScanner,
        builder: (context, state) => const QrScannerScreen(),
      ),
      GoRoute(
        path: AppRoutes.inputDebug,
        builder: (context, state) {
          final input = state.extra! as ScanInput;
          return InputDebugScreen(input: input);
        },
      ),
    ],
  );
}
