import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import 'media_store.dart';

Future<MediaStore> openPlatformMediaStore() async {
  final root = await getApplicationSupportDirectory();
  final directory = Directory('${root.path}/media_cache');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
  }
  return FileMediaStore(directory);
}

class FileMediaStore implements MediaStore {
  FileMediaStore(this.directory);

  final Directory directory;

  File _file(String key) => File('${directory.path}/$key');

  @override
  Future<MediaRef?> read(String key) async {
    final file = _file(key);
    if (!file.existsSync()) return null;
    return MediaRef(key: key, path: file.path);
  }

  @override
  Future<MediaRef> write(String key, Uint8List bytes) async {
    final file = _file(key);
    await file.writeAsBytes(bytes, flush: true);
    return MediaRef(key: key, path: file.path);
  }

  @override
  Future<void> deleteKeys(Iterable<String> keys) async {
    for (final key in keys) {
      final file = _file(key);
      if (file.existsSync()) await file.delete();
    }
  }

  @override
  Future<void> clear() async {
    if (!directory.existsSync()) return;
    await for (final entity in directory.list()) {
      await entity.delete();
    }
  }

  @override
  Future<int> byteSize() async {
    if (!directory.existsSync()) return 0;
    var total = 0;
    await for (final entity in directory.list()) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }
}
