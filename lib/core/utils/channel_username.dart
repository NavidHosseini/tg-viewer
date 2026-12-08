abstract final class ChannelUsername {
  static final RegExp _username = RegExp(r'^[a-z][a-z0-9_]{4,31}$');

  static String? normalize(String raw) {
    var value = raw.trim();
    if (value.isEmpty) return null;
    value = value.replaceAll('"', '').replaceAll("'", '');
    final lower = value.toLowerCase();
    if (lower.startsWith('t.me/') ||
        lower.startsWith('telegram.me/') ||
        lower.startsWith('www.t.me/')) {
      value = 'https://$value';
    }
    final asLower = value.toLowerCase();
    if (asLower.startsWith('http://') || asLower.startsWith('https://')) {
      final uri = Uri.tryParse(value);
      if (uri == null || uri.host.isEmpty) return null;
      final host = uri.host.toLowerCase();
      if (host != 't.me' && host != 'www.t.me' && host != 'telegram.me') {
        return null;
      }
      final parts = uri.pathSegments.where((part) => part.isNotEmpty).toList();
      if (parts.isEmpty) return null;
      if (parts.first == 'joinchat' || parts.first.startsWith('+')) {
        return null;
      }
      if (parts.first == 's') {
        if (parts.length < 2) return null;
        value = parts[1];
      } else {
        value = parts.first;
      }
    } else {
      if (value.startsWith('@')) value = value.substring(1);
      value = value.split('/').first.split('?').first;
    }
    value = value.toLowerCase().replaceAll(' ', '');
    if (!_username.hasMatch(value)) return null;
    return value;
  }
}
