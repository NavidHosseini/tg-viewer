import 'package:flutter/foundation.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import '../../data/models/parsed_channel_page.dart';
import 'telegram_message_parser.dart';

Future<ParsedChannelPage> parseChannelPage(String source) async {
  final map = await compute(parseTelegramChannelPage, source);
  return ParsedChannelPage.fromMap(map);
}

Map<String, dynamic> parseTelegramChannelPage(String source) {
  if (source.trim().isEmpty) {
    return {
      'ok': false,
      'error': 'malformed',
      'messages': <Map<String, dynamic>>[],
    };
  }
  final document = html_parser.parse(source);
  final title =
      _clean(document.querySelector('.tgme_channel_info_header_title')?.text) ??
      _meta(document, 'og:title');
  final description =
      _clean(document.querySelector('.tgme_channel_info_description')?.text) ??
      _meta(document, 'og:description') ??
      '';
  final subscribers = _clean(
    document.querySelector('.tgme_channel_info_counter .counter_value')?.text,
  );
  final avatar =
      _https(_meta(document, 'og:image')) ??
      _https(
        document.querySelector('img.tgme_page_photo_image')?.attributes['src'],
      );

  final messages = <Map<String, dynamic>>[];
  for (final node in document.querySelectorAll('.tgme_widget_message')) {
    final parsed = parseTelegramMessage(node);
    if (parsed != null) messages.add(parsed);
  }
  messages.sort(
    (a, b) => (a['messageId'] as int).compareTo(b['messageId'] as int),
  );

  final before = int.tryParse(
    document.querySelector('a.tme_messages_more')?.attributes['data-before'] ??
        '',
  );

  if ((title == null || title.isEmpty) && messages.isEmpty) {
    return {
      'ok': false,
      'error': 'unavailable',
      'messages': <Map<String, dynamic>>[],
    };
  }

  return {
    'ok': true,
    'title': title ?? '',
    'description': description,
    'subscribers': subscribers,
    'avatarUrl': avatar,
    'beforeMessageId': before,
    'messages': messages,
  };
}

String? _meta(Document document, String property) {
  for (final node in document.querySelectorAll('meta')) {
    if (node.attributes['property'] == property) {
      return _clean(node.attributes['content']);
    }
  }
  return null;
}

String? _https(String? raw) {
  if (raw == null) return null;
  var value = raw.trim();
  if (value.startsWith('//')) value = 'https:$value';
  final uri = Uri.tryParse(value);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
  return uri.toString();
}

String? _clean(String? raw) {
  if (raw == null) return null;
  final value = raw
      .replaceAll('\u00a0', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (value.isEmpty) return null;
  return value;
}
