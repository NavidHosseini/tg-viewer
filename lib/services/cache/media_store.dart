import 'dart:typed_data';

import 'media_store_stub.dart'
    if (dart.library.io) 'media_store_io.dart'
    if (dart.library.html) 'media_store_web.dart';

class MediaRef {
  const MediaRef({required this.key, this.path, this.bytes});

  final String key;
  final String? path;
  final Uint8List? bytes;
}

abstract class MediaStore {
  Future<MediaRef?> read(String key);
  Future<MediaRef> write(String key, Uint8List bytes);
  Future<void> deleteKeys(Iterable<String> keys);
  Future<void> clear();
  Future<int> byteSize();
}

Future<MediaStore> openMediaStore() => openPlatformMediaStore();
