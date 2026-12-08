import 'package:http/http.dart' as http;

http.Client createPlatformHttpClient() {
  throw UnsupportedError('No platform HTTP client is available.');
}
