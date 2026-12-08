import 'package:html/dom.dart';

Map<String, dynamic>? parseTelegramMessage(Element node) {
  final messageId = _messageId(node.attributes['data-post']);
  if (messageId == null) return null;

  final isService = node.classes.contains('service_message');
  final replyElement = node.querySelector('.tgme_widget_message_reply');
  final textElement = _bodyText(node, replyElement);
  final runs = textElement == null
      ? <Map<String, dynamic>>[]
      : _textRuns(textElement);
  _trimRuns(runs);
  final text = runs.map((run) => run['text'] as String).join().trim();

  final forwarded = _clean(
    node.querySelector('.tgme_widget_message_forwarded_from_name')?.text,
  );
  final views = _clean(node.querySelector('.tgme_widget_message_views')?.text);
  final edited = node.querySelector('.tgme_widget_message_edited') != null;
  final date = node
      .querySelector('a.tgme_widget_message_date time')
      ?.attributes['datetime'];

  final photos = <String>[];
  for (final photo in node.querySelectorAll(
    '.tgme_widget_message_photo_wrap',
  )) {
    final url = _styleUrl(photo.attributes['style']);
    if (url != null && !photos.contains(url)) photos.add(url);
  }

  final video = node.querySelector('video.tgme_widget_message_video');
  final videoUrl = _https(video?.attributes['src']);
  final thumb = _styleUrl(
    node.querySelector('.tgme_widget_message_video_thumb')?.attributes['style'],
  );
  final videoDuration = _clean(
    node.querySelector('.message_video_duration')?.text,
  );
  final documentTitle = _clean(
    node.querySelector('.tgme_widget_message_document_title')?.text,
  );
  final documentExtra = _clean(
    node.querySelector('.tgme_widget_message_document_extra')?.text,
  );
  final voiceDuration = _clean(
    node.querySelector('.tgme_widget_message_voice_duration')?.text,
  );
  final unsupported =
      node.querySelector('.message_media_not_supported') != null;
  final pollQuestion = _clean(
    node.querySelector('.tgme_widget_message_poll_question')?.text,
  );
  final pollOptions = <Map<String, dynamic>>[];
  if (pollQuestion != null) {
    for (final option in node.querySelectorAll(
      '.tgme_widget_message_poll_option',
    )) {
      pollOptions.add({
        'text':
            _clean(
              option
                  .querySelector('.tgme_widget_message_poll_option_text')
                  ?.text,
            ) ??
            _clean(option.text) ??
            '',
        'percent': _clean(
          option
              .querySelector('.tgme_widget_message_poll_option_percent')
              ?.text,
        ),
      });
    }
  }

  final reactions = <Map<String, dynamic>>[];
  for (final reaction in node.querySelectorAll('.tgme_reaction')) {
    final emoji = _clean(reaction.querySelector('.emoji')?.text);
    if (emoji == null || emoji.isEmpty) continue;
    reactions.add({
      'emoji': emoji,
      'count':
          _clean(reaction.querySelector('.tgme_reaction_count')?.text) ?? '',
    });
  }

  Map<String, dynamic>? reply;
  if (replyElement != null) {
    reply = {
      'author': _clean(
        replyElement.querySelector('.tgme_widget_message_author')?.text,
      ),
      'text':
          _clean(
            replyElement.querySelector('.tgme_widget_message_text')?.text,
          ) ??
          '',
    };
  }

  final media = <Map<String, dynamic>>[];
  var mediaType = 'text';
  String? mediaUrl;
  if (pollQuestion != null) {
    mediaType = 'poll';
  } else if (video != null || videoUrl != null) {
    mediaType = 'video';
    mediaUrl = videoUrl;
    media.add({
      'type': 'video',
      'url': videoUrl,
      'thumbUrl': thumb,
      'duration': videoDuration,
    });
  } else if (photos.length > 1) {
    mediaType = 'album';
    mediaUrl = photos.first;
    for (final url in photos) {
      media.add({'type': 'image', 'url': url});
    }
  } else if (photos.isNotEmpty) {
    mediaType = 'image';
    mediaUrl = photos.first;
    media.add({'type': 'image', 'url': photos.first});
  } else if (documentTitle != null) {
    mediaType = 'document';
    media.add({
      'type': 'document',
      'title': documentTitle,
      'extra': documentExtra,
    });
  } else if (voiceDuration != null) {
    mediaType = 'voice';
    media.add({'type': 'voice', 'duration': voiceDuration});
  } else if (unsupported) {
    mediaType = 'unsupported';
  } else if (isService) {
    mediaType = 'service';
  }

  return {
    'id': '$messageId',
    'channelId': '',
    'messageId': messageId,
    'text': text,
    'date': date,
    'mediaType': mediaType,
    'mediaUrl': mediaUrl,
    'localMediaPath': null,
    'views': views,
    'reactions': reactions,
    'isForwarded': forwarded != null,
    'forwardedFrom': forwarded,
    'isEdited': edited,
    'reply': reply,
    'media': media,
    'textRuns': runs,
    'poll': pollQuestion == null
        ? null
        : {'question': pollQuestion, 'options': pollOptions},
    'rawMetadata': {'service': isService},
  };
}

int? _messageId(String? dataPost) {
  if (dataPost == null || !dataPost.contains('/')) return null;
  return int.tryParse(dataPost.substring(dataPost.lastIndexOf('/') + 1));
}

Element? _bodyText(Element node, Element? reply) {
  Element? fallback;
  for (final candidate in node.querySelectorAll('.tgme_widget_message_text')) {
    if (reply != null && _inside(reply, candidate)) continue;
    fallback ??= candidate;
    if (candidate.classes.contains('js-message_text')) return candidate;
  }
  return fallback;
}

bool _inside(Element ancestor, Element node) {
  Element? current = node;
  while (current != null) {
    if (identical(current, ancestor)) return true;
    final parent = current.parent;
    current = parent is Element ? parent : null;
  }
  return false;
}

List<Map<String, dynamic>> _textRuns(Element element) {
  final runs = <Map<String, dynamic>>[];
  for (final child in element.nodes) {
    _walk(child, runs);
  }
  return runs;
}

void _walk(
  Node node,
  List<Map<String, dynamic>> runs, {
  bool bold = false,
  bool italic = false,
  bool code = false,
  String? link,
}) {
  if (node is Text) {
    if (node.text.isEmpty) return;
    runs.add({
      'text': node.text.replaceAll('\u00a0', ' '),
      'link': link,
      'bold': bold,
      'italic': italic,
      'code': code,
    });
    return;
  }
  if (node is! Element) return;
  if (node.localName == 'br') {
    runs.add({
      'text': '\n',
      'link': link,
      'bold': bold,
      'italic': italic,
      'code': code,
    });
    return;
  }
  final nextLink = node.localName == 'a'
      ? _https(node.attributes['href'])
      : link;
  final nextBold = bold || node.localName == 'b' || node.localName == 'strong';
  final nextItalic = italic || node.localName == 'i' || node.localName == 'em';
  final nextCode = code || node.localName == 'code';
  for (final child in node.nodes) {
    _walk(
      child,
      runs,
      bold: nextBold,
      italic: nextItalic,
      code: nextCode,
      link: nextLink,
    );
  }
}

void _trimRuns(List<Map<String, dynamic>> runs) {
  if (runs.isEmpty) return;
  runs.first['text'] = (runs.first['text'] as String).trimLeft();
  runs.last['text'] = (runs.last['text'] as String).trimRight();
  runs.removeWhere((run) => (run['text'] as String).isEmpty);
}

String? _styleUrl(String? style) {
  if (style == null) return null;
  final match = RegExp(
    r'''background-image\s*:\s*url\(\s*(['"]?)([^'")]+)\1\s*\)''',
    caseSensitive: false,
  ).firstMatch(style);
  return _https(match?.group(2));
}

String? _https(String? raw) {
  if (raw == null) return null;
  var value = raw.trim();
  if (value.isEmpty) return null;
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
