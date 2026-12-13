import 'package:go_router/go_router.dart';
import 'package:scamlens/features/home/presentation/home_screen.dart';

/// Route paths used across ScamLens.
abstract final class AppRoutes {
  /// Home route path.
  static const String home = '/';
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
    ],
  );
}
