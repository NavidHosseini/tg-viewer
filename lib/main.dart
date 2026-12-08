import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/utils/app_logger.dart';
import 'di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await configureDependencies();
    runApp(const ServerlessTelegramApp());
  } catch (error, stackTrace) {
    AppLogger.error('Failed to start', error, stackTrace);
    runApp(const StartupFailureApp());
  }
}
