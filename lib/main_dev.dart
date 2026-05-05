/// Entry point for the **dev** flavor.
///
/// Run with:
/// ```bash
/// flutter run --flavor dev -t lib/main_dev.dart \
///   --dart-define-from-file=config/dev/app_config.json
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_starter/app/app.dart';
import 'package:flutter_starter/core/config/app_config.dart';
import 'package:flutter_starter/core/logger/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  AppLogger.init(config);
  AppLogger.info('Starting ${config.appName} (${config.flavor.name})');

  runApp(
    ProviderScope(
      overrides: [appConfigProvider.overrideWithValue(config)],
      child: const App(),
    ),
  );
}
