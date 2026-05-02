import 'message_model.dart';

class ChatSessionModel {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<MessageModel> messages;

  const ChatSessionModel({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.messages,
  });

  factory ChatSessionModel.create({String title = 'New Chat'}) {
    final now = DateTime.now();
    return ChatSessionModel(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      createdAt: now,
      updatedAt: now,
      messages: const [],
    );
  }

  ChatSessionModel copyWith({
    String? title,
    DateTime? updatedAt,
    List<MessageModel>? messages,
  }) {
    return ChatSessionModel(
      id: id,
      title: title ?? this.title,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messages: messages ?? this.messages,
    );
  }

  String get preview {
    if (messages.isEmpty) return 'কোনো মেসেজ নেই';
    return messages.last.content;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'messages': messages.map((message) => message.toMap()).toList(),
    };
  }

  factory ChatSessionModel.fromMap(Map<String, dynamic> map) {
    final rawMessages = map['messages'];
    final messages = rawMessages is List
        ? rawMessages
            .whereType<Map>()
            .map((message) => MessageModel.fromMap(
                  Map<String, dynamic>.from(message),
                ))
            .toList()
        : <MessageModel>[];

    final now = DateTime.now();
    return ChatSessionModel(
      id: map['id']?.toString() ?? now.microsecondsSinceEpoch.toString(),
      title: map['title']?.toString().trim().isNotEmpty == true
          ? map['title'].toString()
          : 'New Chat',
      createdAt: DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? now,
      updatedAt: DateTime.tryParse(map['updatedAt']?.toString() ?? '') ?? now,
      messages: messages,
    );
  }
}
