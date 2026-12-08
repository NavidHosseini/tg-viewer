import 'media_store.dart';

Future<MediaStore> openPlatformMediaStore() {
  throw UnsupportedError('Media storage is unavailable on this platform.');
}
