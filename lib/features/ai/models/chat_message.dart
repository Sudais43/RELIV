class ChatMessage {
  final String text;
  final bool isUser; // true if user sent it, false if AI sent it
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}