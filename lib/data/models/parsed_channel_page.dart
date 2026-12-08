import 'channel_message.dart';

class ParsedChannelPage {
  const ParsedChannelPage({
    required this.ok,
    required this.error,
    required this.title,
    required this.description,
    required this.subscribers,
    required this.avatarUrl,
    required this.beforeMessageId,
    required this.messages,
  });

  final bool ok;
  final String? error;
  final String title;
  final String description;
  final String? subscribers;
  final String? avatarUrl;
  final int? beforeMessageId;
  final List<ChannelMessage> messages;

  factory ParsedChannelPage.fromMap(Map<String, dynamic> map) {
    final rawMessages = map['messages'] as List<dynamic>? ?? const [];
    return ParsedChannelPage(
      ok: map['ok'] as bool? ?? false,
      error: map['error'] as String?,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      subscribers: map['subscribers'] as String?,
      avatarUrl: map['avatarUrl'] as String?,
      beforeMessageId: (map['beforeMessageId'] as num?)?.toInt(),
      messages: rawMessages
          .whereType<Map>()
          .map(
            (item) => ChannelMessage.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
    );
  }
}
