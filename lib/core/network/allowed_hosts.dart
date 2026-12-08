bool isDirectPageHost(String host) {
  final value = host.toLowerCase();
  return value == 't.me' || value == 'telegram.me';
}

bool isTranslatePageHost(String host) {
  return host.toLowerCase() == 't-me.translate.goog';
}

bool isAllowedMediaHost(String host) {
  final value = host.toLowerCase();
  if (value == 't.me' ||
      value == 'telegram.me' ||
      value == 'telesco.pe' ||
      value == 'telegram.org') {
    return true;
  }
  const suffixes = <String>[
    '.telesco.pe',
    '.telegram.org',
    '.telegram-cdn.org',
    '.cdn-telegram.org',
  ];
  return suffixes.any(value.endsWith);
}

Uri? sanitizeMediaUri(String raw) {
  final parsed = Uri.tryParse(raw.trim());
  if (parsed == null ||
      parsed.scheme != 'https' ||
      parsed.host.isEmpty ||
      parsed.userInfo.isNotEmpty) {
    return null;
  }
  if (isAllowedMediaHost(parsed.host)) {
    return parsed.removeFragment();
  }
  final restored = restoreTranslateHost(parsed.host);
  if (restored == null) return null;
  return parsed.replace(host: restored).removeFragment();
}

Uri translateMediaUri(Uri canonical) {
  final dashed = canonical.host.toLowerCase().replaceAll('.', '-');
  return canonical.replace(host: '$dashed.translate.goog');
}

String? restoreTranslateHost(String host) {
  final value = host.toLowerCase();
  const suffix = '.translate.goog';
  if (!value.endsWith(suffix)) return null;
  final dashed = value.substring(0, value.length - suffix.length);
  const endings = <(String, String)>[
    ('telegram-cdn-org', '.telegram-cdn.org'),
    ('cdn-telegram-org', '.cdn-telegram.org'),
    ('telesco-pe', '.telesco.pe'),
    ('telegram-org', '.telegram.org'),
  ];
  for (final (token, hostSuffix) in endings) {
    if (dashed != token && !dashed.endsWith('-$token')) continue;
    final prefix = dashed == token
        ? ''
        : dashed.substring(0, dashed.length - token.length - 1);
    final restored = prefix.isEmpty
        ? hostSuffix.substring(1)
        : '$prefix$hostSuffix';
    if (isAllowedMediaHost(restored)) return restored;
  }
  return null;
}
