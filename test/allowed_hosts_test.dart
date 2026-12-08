import 'package:flutter_test/flutter_test.dart';
import 'package:serverless_telegram/core/network/allowed_hosts.dart';

void main() {
  test('allows Telegram preview and media hosts only', () {
    expect(
      sanitizeMediaUri('https://cdn4.telesco.pe/file/a.jpg')?.host,
      'cdn4.telesco.pe',
    );
    expect(sanitizeMediaUri('http://cdn4.telesco.pe/file/a.jpg'), isNull);
    expect(sanitizeMediaUri('https://evil.example/a.jpg'), isNull);
    expect(sanitizeMediaUri('https://nottelesco.pe/a.jpg'), isNull);
    expect(
      sanitizeMediaUri(
        'https://cdn4-telesco-pe.translate.goog/file/a.jpg',
      )?.host,
      'cdn4.telesco.pe',
    );
  });

  test('builds a translate media host from an allowed host', () {
    final canonical = sanitizeMediaUri('https://cdn4.telesco.pe/file/a.jpg')!;
    expect(translateMediaUri(canonical).host, 'cdn4-telesco-pe.translate.goog');
    expect(isDirectPageHost('t.me'), isTrue);
    expect(isDirectPageHost('evil.t.me.example'), isFalse);
    expect(isTranslatePageHost('t-me.translate.goog'), isTrue);
    expect(isTranslatePageHost('evil.translate.goog'), isFalse);
  });
}
