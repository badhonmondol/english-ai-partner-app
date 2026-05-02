enum MessageRole { user, assistant }

enum MessageType { text, error, system }

class MessageModel {
  final String id;
  final String content;
  final MessageRole role;
  final MessageType type;
  final DateTime timestamp;
  final bool hasCorrection;
  final String? correctionText;

  MessageModel({
    required this.id,
    required this.content,
    required this.role,
    this.type = MessageType.text,
    DateTime? timestamp,
    this.hasCorrection = false,
    this.correctionText,
  }) : timestamp = timestamp ?? DateTime.now();

  factory MessageModel.user(String content) {
    return MessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      content: content,
      role: MessageRole.user,
    );
  }

  factory MessageModel.assistant(String content, {String? correction}) {
    return MessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      content: content,
      role: MessageRole.assistant,
      hasCorrection: correction != null,
      correctionText: correction,
    );
  }

  factory MessageModel.error(String content) {
    return MessageModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      content: content,
      role: MessageRole.assistant,
      type: MessageType.error,
    );
  }

  Map<String, dynamic> toApiFormat() {
    return {
      'role': role == MessageRole.user ? 'user' : 'assistant',
      'content': content,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'role': role.name,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'hasCorrection': hasCorrection,
      'correctionText': correctionText,
    };
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    final roleName = map['role']?.toString();
    final typeName = map['type']?.toString();

    return MessageModel(
      id: map['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      content: map['content']?.toString() ?? '',
      role: MessageRole.values.firstWhere(
        (role) => role.name == roleName,
        orElse: () => MessageRole.assistant,
      ),
      type: MessageType.values.firstWhere(
        (type) => type.name == typeName,
        orElse: () => MessageType.text,
      ),
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      hasCorrection: map['hasCorrection'] == true,
      correctionText: map['correctionText']?.toString(),
    );
  }
}
