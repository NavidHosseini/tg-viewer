class TextRun {
  const TextRun({
    required this.text,
    this.link,
    this.bold = false,
    this.italic = false,
    this.code = false,
  });

  final String text;
  final String? link;
  final bool bold;
  final bool italic;
  final bool code;

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'link': link,
      'bold': bold,
      'italic': italic,
      'code': code,
    };
  }

  factory TextRun.fromJson(Map<String, dynamic> json) {
    return TextRun(
      text: json['text'] as String? ?? '',
      link: json['link'] as String?,
      bold: json['bold'] as bool? ?? false,
      italic: json['italic'] as bool? ?? false,
      code: json['code'] as bool? ?? false,
    );
  }
}

class MessageMedia {
  const MessageMedia({
    required this.type,
    this.url,
    this.thumbUrl,
    this.localPath,
    this.title,
    this.extra,
    this.duration,
  });

  final String type;
  final String? url;
  final String? thumbUrl;
  final String? localPath;
  final String? title;
  final String? extra;
  final String? duration;

  MessageMedia copyWith({String? localPath}) {
    return MessageMedia(
      type: type,
      url: url,
      thumbUrl: thumbUrl,
      localPath: localPath ?? this.localPath,
      title: title,
      extra: extra,
      duration: duration,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'url': url,
      'thumbUrl': thumbUrl,
      'localPath': localPath,
      'title': title,
      'extra': extra,
      'duration': duration,
    };
  }

  factory MessageMedia.fromJson(Map<String, dynamic> json) {
    return MessageMedia(
      type: json['type'] as String? ?? 'image',
      url: json['url'] as String?,
      thumbUrl: json['thumbUrl'] as String?,
      localPath: json['localPath'] as String?,
      title: json['title'] as String?,
      extra: json['extra'] as String?,
      duration: json['duration'] as String?,
    );
  }
}

class MessageReaction {
  const MessageReaction({required this.emoji, required this.count});

  final String emoji;
  final String count;

  Map<String, dynamic> toJson() => {'emoji': emoji, 'count': count};

  factory MessageReaction.fromJson(Map<String, dynamic> json) {
    return MessageReaction(
      emoji: json['emoji'] as String? ?? '',
      count: json['count'] as String? ?? '',
    );
  }
}

class MessageReply {
  const MessageReply({required this.author, required this.text});

  final String? author;
  final String text;

  Map<String, dynamic> toJson() => {'author': author, 'text': text};

  factory MessageReply.fromJson(Map<String, dynamic> json) {
    return MessageReply(
      author: json['author'] as String?,
      text: json['text'] as String? ?? '',
    );
  }
}

class PollChoice {
  const PollChoice({required this.text, this.percent});

  final String text;
  final String? percent;

  Map<String, dynamic> toJson() => {'text': text, 'percent': percent};

  factory PollChoice.fromJson(Map<String, dynamic> json) {
    return PollChoice(
      text: json['text'] as String? ?? '',
      percent: json['percent'] as String?,
    );
  }
}

class PollPreview {
  const PollPreview({required this.question, required this.options});

  final String question;
  final List<PollChoice> options;

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options.map((option) => option.toJson()).toList(),
    };
  }

  factory PollPreview.fromJson(Map<String, dynamic> json) {
    final raw = json['options'] as List<dynamic>? ?? const [];
    return PollPreview(
      question: json['question'] as String? ?? '',
      options: raw
          .whereType<Map>()
          .map((item) => PollChoice.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
    );
  }
}

class ChannelMessage {
  const ChannelMessage({
    required this.id,
    required this.channelId,
    required this.messageId,
    required this.text,
    required this.date,
    required this.mediaType,
    required this.mediaUrl,
    required this.localMediaPath,
    required this.views,
    required this.reactions,
    required this.isForwarded,
    required this.forwardedFrom,
    required this.isEdited,
    required this.reply,
    required this.media,
    required this.textRuns,
    required this.poll,
    required this.rawMetadata,
  });

  final String id;
  final String channelId;
  final int messageId;
  final String text;
  final DateTime? date;
  final String mediaType;
  final String? mediaUrl;
  final String? localMediaPath;
  final String? views;
  final List<MessageReaction> reactions;
  final bool isForwarded;
  final String? forwardedFrom;
  final bool isEdited;
  final MessageReply? reply;
  final List<MessageMedia> media;
  final List<TextRun> textRuns;
  final PollPreview? poll;
  final Map<String, dynamic> rawMetadata;

  ChannelMessage copyWith({
    String? id,
    String? channelId,
    String? localMediaPath,
    List<MessageMedia>? media,
  }) {
    return ChannelMessage(
      id: id ?? this.id,
      channelId: channelId ?? this.channelId,
      messageId: messageId,
      text: text,
      date: date,
      mediaType: mediaType,
      mediaUrl: mediaUrl,
      localMediaPath: localMediaPath ?? this.localMediaPath,
      views: views,
      reactions: reactions,
      isForwarded: isForwarded,
      forwardedFrom: forwardedFrom,
      isEdited: isEdited,
      reply: reply,
      media: media ?? this.media,
      textRuns: textRuns,
      poll: poll,
      rawMetadata: rawMetadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'channelId': channelId,
      'messageId': messageId,
      'text': text,
      'date': date?.toUtc().toIso8601String(),
      'mediaType': mediaType,
      'mediaUrl': mediaUrl,
      'localMediaPath': localMediaPath,
      'views': views,
      'reactions': reactions.map((item) => item.toJson()).toList(),
      'isForwarded': isForwarded,
      'forwardedFrom': forwardedFrom,
      'isEdited': isEdited,
      'reply': reply?.toJson(),
      'media': media.map((item) => item.toJson()).toList(),
      'textRuns': textRuns.map((item) => item.toJson()).toList(),
      'poll': poll?.toJson(),
      'rawMetadata': rawMetadata,
    };
  }

  factory ChannelMessage.fromJson(Map<String, dynamic> json) {
    return ChannelMessage(
      id: json['id'] as String,
      channelId: json['channelId'] as String,
      messageId: (json['messageId'] as num).toInt(),
      text: json['text'] as String? ?? '',
      date: json['date'] is String
          ? DateTime.tryParse(json['date'] as String)?.toUtc()
          : null,
      mediaType: json['mediaType'] as String? ?? 'text',
      mediaUrl: json['mediaUrl'] as String?,
      localMediaPath: json['localMediaPath'] as String?,
      views: json['views'] as String?,
      reactions: _list(json['reactions'], MessageReaction.fromJson),
      isForwarded: json['isForwarded'] as bool? ?? false,
      forwardedFrom: json['forwardedFrom'] as String?,
      isEdited: json['isEdited'] as bool? ?? false,
      reply: json['reply'] is Map
          ? MessageReply.fromJson(
              Map<String, dynamic>.from(json['reply'] as Map),
            )
          : null,
      media: _list(json['media'], MessageMedia.fromJson),
      textRuns: _list(json['textRuns'], TextRun.fromJson),
      poll: json['poll'] is Map
          ? PollPreview.fromJson(Map<String, dynamic>.from(json['poll'] as Map))
          : null,
      rawMetadata: json['rawMetadata'] is Map
          ? Map<String, dynamic>.from(json['rawMetadata'] as Map)
          : const {},
    );
  }
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic> json) decode) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((item) => decode(Map<String, dynamic>.from(item)))
      .toList();
}
