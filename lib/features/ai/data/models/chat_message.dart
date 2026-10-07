import 'package:cloud_firestore/cloud_firestore.dart';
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
    final timestampRaw = map['timestamp'];
    DateTime timestamp;
    if (timestampRaw is Timestamp) {
      timestamp = timestampRaw.toDate();
    } else if (timestampRaw is int) {
      timestamp = DateTime.fromMillisecondsSinceEpoch(timestampRaw);
    } else {
      timestamp =
          DateTime.tryParse(timestampRaw?.toString() ?? '') ?? DateTime.now();
    }
    return ChatMessage(
      text: map['text']?.toString() ?? '',
      isUser: map['isUser'] == true,
      timestamp: timestamp,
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
