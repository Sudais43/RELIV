import 'health_assistant_response.dart';

class ChatMessage {
  final String text;
  final bool isUser; // true if user sent it, false if AI sent it
  final DateTime timestamp;
  final HealthAssistantResponse? assistantResponse;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.assistantResponse,
  });

  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'assistantResponse': assistantResponse?.toMap(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final assistantResponseRaw = map['assistantResponse'];
    return ChatMessage(
      text: map['text']?.toString() ?? '',
      isUser: map['isUser'] == true,
      timestamp:
          DateTime.tryParse(map['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      assistantResponse: assistantResponseRaw is Map<String, dynamic>
          ? HealthAssistantResponse.fromMap(assistantResponseRaw)
          : assistantResponseRaw is Map
              ? HealthAssistantResponse.fromMap(
                  Map<String, dynamic>.from(assistantResponseRaw),
                )
              : null,
    );
  }
}