import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../core/network/allowed_hosts.dart';
import '../../core/network/app_exceptions.dart';
import '../../core/network/app_http.dart';
import '../../core/utils/app_logger.dart';
import '../cache/media_store.dart';

class TelegramMediaService {
  TelegramMediaService({required AppHttp http, required MediaStore store})
    : _http = http,
      _store = store;

  final AppHttp _http;
  final MediaStore _store;

  Future<String?> cacheUrl(String? raw) async {
    final uri = raw == null ? null : sanitizeMediaUri(raw);
    if (uri == null) return null;
    final key = sha256.convert(utf8.encode(uri.toString())).toString();
    final existing = await _store.read(key);
    if (existing != null) return key;
    try {
      final bytes = await _download(uri);
      await _store.write(key, Uint8List.fromList(bytes));
      return key;
    } catch (error) {
      AppLogger.error('Media download failed', error);
      return null;
    }
  }

  Future<List<int>> _download(Uri canonical) async {
    try {
      return await _http.getBytes(canonical, allowHost: isAllowedMediaHost);
    } on AppException {
      final translated = translateMediaUri(canonical);
      return _http.getBytes(
        translated,
        allowHost: (host) => host == translated.host.toLowerCase(),
      );
    }
  }
}
