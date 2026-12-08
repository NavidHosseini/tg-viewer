import 'dart:convert';

import '../../core/storage/settings_store.dart';
import '../models/app_settings.dart';

class SettingsRepository {
  SettingsRepository(this._store);

  static const String storageKey = 'app_settings';

  final SettingsStore _store;

  Future<AppSettings> current() async {
    final raw = await _store.read(storageKey);
    if (raw == null || raw.isEmpty) return AppSettings.defaults;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return AppSettings.defaults;
    return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
  }

  Future<void> save(AppSettings settings) {
    return _store.write(storageKey, jsonEncode(settings.toJson()));
  }
}
