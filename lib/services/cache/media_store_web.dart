import 'dart:typed_data';

import 'package:hive/hive.dart';

import 'media_store.dart';

Future<MediaStore> openPlatformMediaStore() async {
  final box = await Hive.openBox<Uint8List>('media_blobs');
  return HiveMediaStore(box);
}

class HiveMediaStore implements MediaStore {
  HiveMediaStore(this._box);

  final Box<Uint8List> _box;
  final Map<String, Uint8List> _memory = {};

  @override
  Future<MediaRef?> read(String key) async {
    final bytes = _memory[key] ?? _box.get(key);
    if (bytes == null) return null;
    _memory[key] = bytes;
    return MediaRef(key: key, bytes: bytes);
  }

  @override
  Future<MediaRef> write(String key, Uint8List bytes) async {
    await _box.put(key, bytes);
    _memory[key] = bytes;
    return MediaRef(key: key, bytes: bytes);
  }

  @override
  Future<void> deleteKeys(Iterable<String> keys) async {
    for (final key in keys) {
      _memory.remove(key);
    }
    await _box.deleteAll(keys);
  }

  @override
  Future<void> clear() async {
    _memory.clear();
    await _box.clear();
  }

  @override
  Future<int> byteSize() async {
    var total = 0;
    for (final value in _box.values) {
      total += value.length;
    }
    return total;
  }
}
