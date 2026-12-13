import 'package:scamlens/bootstrap.dart';
import 'package:scamlens/core/config/app_config.dart';

Future<void> main() async {
  await bootstrap(fallbackEnvironment: AppEnvironment.prod);
}
