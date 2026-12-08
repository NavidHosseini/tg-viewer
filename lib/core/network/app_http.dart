import 'dart:async';

import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import 'app_exceptions.dart';

class AppHttp {
  AppHttp(this._client);

  final http.Client _client;

  static const Map<String, String> _headers = {
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
    'Accept-Language': 'en',
    'Cache-Control': 'no-cache',
  };

  Future<String> getHtml(
    Uri uri, {
    required bool Function(String host) allowHost,
  }) async {
    final response = await _send(uri, allowHost: allowHost);
    return response.body;
  }

  Future<List<int>> getBytes(
    Uri uri, {
    required bool Function(String host) allowHost,
  }) async {
    final response = await _send(uri, allowHost: allowHost);
    if (response.bodyBytes.length > AppConstants.maxMediaBytes) {
      throw const NetworkException(413);
    }
    return response.bodyBytes;
  }

  Future<http.Response> _send(
    Uri uri, {
    required bool Function(String host) allowHost,
  }) async {
    _require(uri, allowHost);
    try {
      final response = await _client
          .get(uri, headers: _headers)
          .timeout(AppConstants.responseTimeout);
      final finalUri = response.request?.url ?? uri;
      _require(finalUri, allowHost);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(response.statusCode);
      }
      return response;
    } on AppException {
      rethrow;
    } on TimeoutException {
      throw const NetworkException();
    } catch (_) {
      throw const NetworkException();
    }
  }

  void _require(Uri uri, bool Function(String host) allowHost) {
    if (uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        !allowHost(uri.host.toLowerCase())) {
      throw const DisallowedUrlException();
    }
  }
}
