import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../constants/app_constants.dart';

http.Client createPlatformHttpClient() {
  final ioClient = HttpClient()
    ..connectionTimeout = AppConstants.connectionTimeout
    ..idleTimeout = const Duration(seconds: 20);
  return IOClient(ioClient);
}
