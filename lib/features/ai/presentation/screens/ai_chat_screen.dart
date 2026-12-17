import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:reliv/features/ai/data/services/chat_service.dart';
import 'package:reliv/core/presentation/widgets/glass_card.dart';
import 'package:reliv/features/ai/presentation/widgets/health_assistant_response_view.dart';
import '../../../../core/presentation/theme/app_theme.dart';
import '../../../../core/presentation/theme/color_system.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/chat_message.dart';
import '../widgets/date_divider.dart'; // Ensure this file exists
import 'package:cloud_functions/cloud_functions.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  // 1. Initialize the Service here
  final ChatService _chatService = ChatService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const int _maxStoredMessages = 300;

  final List<ChatMessage> _messages = [];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isDbLoading = true;
  Box? _chatBox;
  Timer? _scrollDebounce;
  DateTime? _lastScrollAt;
  static const Duration _scrollThrottle = Duration(milliseconds: 200);

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _chatBox = await Hive.openBox('chat_history');
    await _loadMessages();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _formatDateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return "Today";
    } else if (messageDate == yesterday) {
      return "Yesterday";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  void _trimMessagesIfNeeded() {
    if (_messages.length <= _maxStoredMessages) {
      return;
    }
    final overflow = _messages.length - _maxStoredMessages;
    _messages.removeRange(0, overflow);
  }

  Map<String, dynamic> _messageToMap(ChatMessage message) {
    return message.toMap();
  }

  ChatMessage _messageFromMap(Map<String, dynamic> map) {
    return ChatMessage.fromMap(map);
  }

  Future<void> _migrateLegacyMessages(List<dynamic> legacy) async {
    if (_chatBox == null) return;
    if (legacy.isEmpty) {
      await _chatBox!.delete('messages');
      return;
    }

    for (final raw in legacy) {
      if (raw is Map) {
        final map = Map<String, dynamic>.from(raw);
        await _chatBox!.add(map);
      }
    }
    await _chatBox!.delete('messages');
  }

  Future<void> _trimStoredMessagesIfNeeded() async {
    if (_chatBox == null) return;
    final keys = _chatBox!.keys.whereType<int>().toList()..sort();
    if (keys.length <= _maxStoredMessages) {
      return;
    }
    final overflow = keys.length - _maxStoredMessages;
    await _chatBox!.deleteAll(keys.take(overflow));
  }

  Future<void> _appendMessage(ChatMessage message) async {
    if (_chatBox == null) return;
    await _chatBox!.add(_messageToMap(message));
    await _appendMessageToFireStore(message);
    await _trimStoredMessagesIfNeeded();
  }

  Future<void> _appendMessageToFireStore(ChatMessage message) async {
    try {
      await _firestore.collection('chat_messages').add({
        'text': message.text,
        'isUser': message.isUser,
        'timestamp': Timestamp.fromDate(message.timestamp),
        'assistantResponse': message.assistantResponse?.toMap(),
        'userId': FirebaseAuth.instance.currentUser?.uid,
      });
    } catch (e) {
      debugPrint('Error appending message to Firestore: $e');
    }
  }

  Future<void> _loadMessages() async {
    if (_chatBox == null) return;
    final storedMessages = _chatBox!.get('messages');
    if (storedMessages is List) {
      await _migrateLegacyMessages(storedMessages);
    }

    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    try {
      final firebaseChatHistory = await _firestore
          .collection('chat_messages')
          .where('userId', isEqualTo: currentUserId)
          .orderBy('timestamp')
          .get();

      if (firebaseChatHistory.docs.isEmpty) {
        final welcome = ChatMessage(
          text:
              "Hello! I'm your Reliv AI health companion. How can I assist you with your health goals today?",
          isUser: false,
          timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
        );
        _messages.add(welcome);
        await _appendMessage(welcome);
      } else {
        final loaded = firebaseChatHistory.docs
            .map(
              (doc) => _messageFromMap(Map<String, dynamic>.from(doc.data())),
            )
            .toList(growable: false);
        _messages.addAll(loaded);
      }
    } catch (e) {
      debugPrint('Error loading Firestore chat history: $e');
      final keys = _chatBox!.keys.whereType<int>().toList()..sort();
      for (final key in keys) {
        final raw = _chatBox!.get(key);
        if (raw is Map) {
          _messages.add(_messageFromMap(Map<String, dynamic>.from(raw)));
        }
      }

      if (_messages.isEmpty) {
        _messages.add(
          ChatMessage(
            text:
                "Hello! I'm your Reliv AI health companion. How can I assist you with your health goals today?",
            isUser: false,
            timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
          ),
        );
      }
    }

    _trimMessagesIfNeeded();
    unawaited(_trimStoredMessagesIfNeeded());
    if (!mounted) return;
    setState(() {
      _isDbLoading = false;
    });
    _scrollToBottom();
  }

  void _handleSend() async {
    if (_isTyping) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();

    // 2. Update UI: Add User Message
    final userMessage = ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMessage);
      _trimMessagesIfNeeded();
      _controller.clear();
      _isTyping = true;
    });

    unawaited(_appendMessage(userMessage));

    _scrollToBottom();

    // 3. Logic: Get Response from Service
    // The service now handles the try/catch and error messages internally
    try {
      final response = await _chatService.sendMessage(text);

      if (mounted) {
        final aiMessage = ChatMessage(
          text: response.chatResponse.isNotEmpty
              ? response.chatResponse
              : 'No assistant response returned.',
          isUser: false,
          timestamp: DateTime.now(),
          assistantResponse: response,
        );
        setState(() {
          _isTyping = false;
          _messages.add(aiMessage);
          _trimMessagesIfNeeded();
        });
        unawaited(_appendMessage(aiMessage));
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        final errorText = e is FirebaseFunctionsException
            ? 'Error (${e.code}): ${e.message}'
            : 'Something went wrong. Please try again.';

        final errorMessage = ChatMessage(
          text: errorText,
          isUser: false,
          timestamp: DateTime.now(),
        );
        setState(() {
          _isTyping = false;
          _messages.add(errorMessage);
          _trimMessagesIfNeeded();
        });
        unawaited(_appendMessage(errorMessage));
        _scrollToBottom();

        debugPrint('healthAssistant error: $e');
      }
    }
  }

  void _scrollToBottom() {
    _scrollDebounce?.cancel();
    _scrollDebounce = Timer(const Duration(milliseconds: 80), () {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      final now = DateTime.now();
      if (_lastScrollAt != null &&
          now.difference(_lastScrollAt!) < _scrollThrottle) {
        return;
      }
      _lastScrollAt = now;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppTheme.colors(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: palette.background,
      appBar: AppBar(
        title: Text('Reliv AI'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAIExplanation(context),
          ),
        ],
      ),
      body: _isDbLoading
          ? Center(child: CircularProgressIndicator(color: palette.primary))
          : Column(
              children: [
                // Chat Messages List
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show Typing Indicator at the bottom if waiting
                      if (index == _messages.length) {
                        return FadeIn(
                          duration: const Duration(milliseconds: 300),
                          child: _TypingIndicator(
                            isDark: isDark,
                            palette: palette,
                          ),
                        );
                      }

                      final message = _messages[index];
                      bool showDateHeader = false;
                      final shouldAnimate =
                          index >=
                          (_messages.length - 3).clamp(0, _messages.length);

                      if (index == 0) {
                        showDateHeader = true;
                      } else {
                        final prevMessage = _messages[index - 1];
                        if (!_isSameDay(
                          message.timestamp,
                          prevMessage.timestamp,
                        )) {
                          showDateHeader =
                              true; // The day changed! Show the header.
                        }
                      }

                      final bubble = message.isUser
                          ? _ChatBubble(
                              message: message.text,
                              isUser: true,
                              isDark: isDark,
                              palette: palette,
                            )
                          : message.assistantResponse != null
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GlassCard(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: HealthAssistantResponseView(
                                    response: message.assistantResponse!,
                                  ),
                                ),
                              ),
                            )
                          : _ChatBubble(
                              message: message.text,
                              isUser: false,
                              isDark: isDark,
                              palette: palette,
                            );

                      return Column(
                        children: [
                          if (showDateHeader)
                            DateDivider(
                              dateText: _formatDateLabel(message.timestamp),
                              palette: palette,
                            ),
                          if (shouldAnimate)
                            FadeInUp(
                              duration: const Duration(milliseconds: 400),
                              from: 20,
                              child: bubble,
                            )
                          else
                            bubble,
                        ],
                      );
                    },
                  ),
                ),

                // Input Bar
                _ChatInputBar(
                  controller: _controller,
                  onSend: _handleSend,
                  isSending: _isTyping,
                  isDark: isDark,
                  palette: palette,
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _scrollDebounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _showAIExplanation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About Reliv AI'),
        content: Text(
          'Reliv AI is your personal health companion. '
          '\n\nNote: Always consult healthcare professionals for medical decisions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Got it'),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
//  UI WIDGETS (Unchanged)
// ============================================================================

class _ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final bool isDark;
  final ColorPalette palette;

  const _ChatBubble({
    required this.message,
    required this.isUser,
    required this.isDark,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final bubbleColor = isUser ? palette.primary : palette.surface;

    final textColor = isUser ? AppColors.snow : palette.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser)
            Container(
              width: 3,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.softTeal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          if (!isUser) const SizedBox(width: 8),

          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: Radius.circular(isUser ? 4 : 18),
                  bottomLeft: const Radius.circular(18),
                  bottomRight: const Radius.circular(18),
                ),
                boxShadow: isUser && isDark
                    ? [
                        BoxShadow(
                          color: AppColors.tealShimmer.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                message,
                style: TextStyle(color: textColor, fontSize: 15, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isSending;
  final bool isDark;
  final ColorPalette palette;

  const _ChatInputBar({
    required this.controller,
    required this.onSend,
    required this.isSending,
    required this.isDark,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(
          top: BorderSide(
            color: palette.textPrimary.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: (isDark ? AppColors.tealBreeze : AppColors.honolulu)
                      .withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: controller,
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: isSending ? null : (_) => onSend(),
                style: TextStyle(color: palette.textPrimary, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Ask about your health...',
                  hintStyle: TextStyle(
                    color: palette.textPrimary.withValues(alpha: 0.5),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (isSending)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'Sending...',
                style: TextStyle(
                  color: palette.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          Material(
            color: isSending ? palette.surfaceVariant : palette.primary,
            borderRadius: BorderRadius.circular(28),
            child: InkWell(
              onTap: isSending ? null : onSend,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_upward_rounded,
                  color: isSending
                      ? palette.textPrimary.withValues(alpha: 0.5)
                      : palette.onPrimary,
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatelessWidget {
  final bool isDark;
  final ColorPalette palette;

  const _TypingIndicator({required this.isDark, required this.palette});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 24,
            decoration: BoxDecoration(
              color: palette.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DotAnimation(delay: 0, isDark: isDark),
                const SizedBox(width: 4),
                _DotAnimation(delay: 200, isDark: isDark),
                const SizedBox(width: 4),
                _DotAnimation(delay: 400, isDark: isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DotAnimation extends StatefulWidget {
  final int delay;
  final bool isDark;

  const _DotAnimation({required this.delay, required this.isDark});

  @override
  State<_DotAnimation> createState() => _DotAnimationState();
}

class _DotAnimationState extends State<_DotAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          color: AppTheme.colors(context).primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
