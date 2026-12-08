class Channel {
  const Channel({
    required this.id,
    required this.username,
    required this.title,
    required this.description,
    required this.avatarPath,
    required this.subscriberCount,
    required this.lastMessage,
    required this.lastMessageType,
    required this.lastMessageDate,
    required this.lastReadMessageId,
    this.readingMessageId,
    required this.unreadCount,
    required this.isPinned,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String username;
  final String title;
  final String description;
  final String? avatarPath;
  final String? subscriberCount;
  final String lastMessage;
  final String lastMessageType;
  final DateTime? lastMessageDate;
  final int? lastReadMessageId;
  final int? readingMessageId;
  final int unreadCount;
  final bool isPinned;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  static const Object _unset = Object();

  Channel copyWith({
    String? id,
    String? username,
    String? title,
    String? description,
    Object? avatarPath = _unset,
    Object? subscriberCount = _unset,
    String? lastMessage,
    String? lastMessageType,
    Object? lastMessageDate = _unset,
    Object? lastReadMessageId = _unset,
    Object? readingMessageId = _unset,
    int? unreadCount,
    bool? isPinned,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Channel(
      id: id ?? this.id,
      username: username ?? this.username,
      title: title ?? this.title,
      description: description ?? this.description,
      avatarPath: avatarPath == _unset
          ? this.avatarPath
          : avatarPath as String?,
      subscriberCount: subscriberCount == _unset
          ? this.subscriberCount
          : subscriberCount as String?,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageType: lastMessageType ?? this.lastMessageType,
      lastMessageDate: lastMessageDate == _unset
          ? this.lastMessageDate
          : lastMessageDate as DateTime?,
      lastReadMessageId: lastReadMessageId == _unset
          ? this.lastReadMessageId
          : lastReadMessageId as int?,
      readingMessageId: readingMessageId == _unset
          ? this.readingMessageId
          : readingMessageId as int?,
      unreadCount: unreadCount ?? this.unreadCount,
      isPinned: isPinned ?? this.isPinned,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'title': title,
      'description': description,
      'avatarPath': avatarPath,
      'subscriberCount': subscriberCount,
      'lastMessage': lastMessage,
      'lastMessageType': lastMessageType,
      'lastMessageDate': lastMessageDate?.toUtc().toIso8601String(),
      'lastReadMessageId': lastReadMessageId,
      'readingMessageId': readingMessageId,
      'unreadCount': unreadCount,
      'isPinned': isPinned,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toUtc().toIso8601String(),
      'updatedAt': updatedAt.toUtc().toIso8601String(),
    };
  }

  factory Channel.fromJson(Map<String, dynamic> json) {
    return Channel(
      id: json['id'] as String,
      username: json['username'] as String,
      title: json['title'] as String? ?? json['username'] as String,
      description: json['description'] as String? ?? '',
      avatarPath: json['avatarPath'] as String?,
      subscriberCount: json['subscriberCount'] as String?,
      lastMessage: json['lastMessage'] as String? ?? '',
      lastMessageType: json['lastMessageType'] as String? ?? 'text',
      lastMessageDate: _date(json['lastMessageDate']),
      lastReadMessageId: (json['lastReadMessageId'] as num?)?.toInt(),
      readingMessageId: (json['readingMessageId'] as num?)?.toInt(),
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      isPinned: json['isPinned'] as bool? ?? false,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      createdAt: _date(json['createdAt']) ?? DateTime.now().toUtc(),
      updatedAt: _date(json['updatedAt']) ?? DateTime.now().toUtc(),
    );
  }
}

DateTime? _date(Object? value) {
  if (value is! String || value.isEmpty) return null;
  return DateTime.tryParse(value)?.toUtc();
}
