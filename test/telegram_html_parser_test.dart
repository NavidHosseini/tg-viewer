import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:serverless_telegram/data/models/parsed_channel_page.dart';
import 'package:serverless_telegram/services/telegram/telegram_html_parser.dart';

void main() {
  late ParsedChannelPage page;

  setUpAll(() {
    final source = File('test/fixtures/channel_page.html').readAsStringSync();
    page = ParsedChannelPage.fromMap(parseTelegramChannelPage(source));
  });

  test('extracts channel information', () {
    expect(page.ok, isTrue);
    expect(page.title, 'Telegram News');
    expect(page.description, 'Official updates');
    expect(page.subscribers, '10.1M');
    expect(page.avatarUrl, 'https://cdn4.telesco.pe/file/avatar.jpg');
  });

  test('extracts messages in chronological order', () {
    expect(page.messages.map((message) => message.messageId), [
      10,
      11,
      12,
      13,
      14,
      15,
      16,
    ]);
  });

  test('extracts text, links, replies, forwards, reactions, and edits', () {
    final message = page.messages.first;
    expect(message.text, contains('Hello'));
    expect(message.text, contains('سلام'));
    expect(
      message.textRuns.any((run) => run.link == 'https://telegram.org'),
      isTrue,
    );
    expect(message.text, isNot(contains('Quoted line')));
    expect(message.reply?.text, 'Quoted line');
    expect(message.isForwarded, isTrue);
    expect(message.forwardedFrom, 'Durov');
    expect(message.isEdited, isTrue);
    expect(message.views, '1.2K');
    expect(message.reactions.single.emoji, '👍');
    expect(message.reactions.single.count, '12');
    expect(message.date, DateTime.parse('2026-03-20T12:00:00+00:00').toUtc());
  });

  test('extracts albums, videos, documents, voice, polls, and fallbacks', () {
    expect(page.messages[1].mediaType, 'album');
    expect(page.messages[1].media, hasLength(2));
    expect(page.messages[2].mediaType, 'video');
    expect(page.messages[2].media.single.duration, '0:12');
    expect(page.messages[2].media.single.thumbUrl, contains('thumb.jpg'));
    expect(page.messages[3].mediaType, 'document');
    expect(page.messages[3].media.single.title, 'notes.pdf');
    expect(page.messages[4].mediaType, 'voice');
    expect(page.messages[5].mediaType, 'poll');
    expect(page.messages[5].poll?.options.single.percent, '70%');
    expect(page.messages[6].mediaType, 'unsupported');
    expect(page.messages[6].text, 'Fallback text');
  });

  test('reads the older-page cursor', () {
    expect(page.beforeMessageId, 9);
  });

  test('marks an empty page as unavailable', () {
    final empty = parseTelegramChannelPage('<html><body>nothing</body></html>');
    expect(empty['ok'], isFalse);
    expect(empty['error'], 'unavailable');
  });

  test('marks a blank document as malformed', () {
    final blank = parseTelegramChannelPage('   ');
    expect(blank['error'], 'malformed');
  });
}
