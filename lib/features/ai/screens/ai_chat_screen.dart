import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_system.dart';
import '../models/chat_message.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Hello! I'm your Reliv AI health companion. How can I assist you with your health goals today?",
      role: MessageRole.assistant,
      timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
    ),
  ];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  void _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Haptic feedback on send
    HapticFeedback.lightImpact();

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        role: MessageRole.user,
        timestamp: DateTime.now(),
      ));
      _controller.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    // Simulate AI response
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isTyping = false;
        _messages.add(ChatMessage(
          text: _getMockResponse(text),
          role: MessageRole.assistant,
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    }
  }

  String _getMockResponse(String query) {
    final q = query.toLowerCase();
    if (q.contains('med')) {
      return "It's important to take your medications at the same time every day for maximum effectiveness. Would you like me to set a reminder?";
    }
    if (q.contains('meal') || q.contains('food')) {
      return "Your protein intake is slightly low today. Consider adding some nuts or Greek yogurt to your next snack.";
    }
    return "That's an interesting question. Based on your recent health logs, I recommend focusing on consistent sleep patterns this week.";
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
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
      body: Column(
        children: [
          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return FadeIn(
                    duration: const Duration(milliseconds: 300),
                    child: _TypingIndicator(isDark: isDark, palette: palette),
                  );
                }
                final message = _messages[index];
                final isUser = message.role == MessageRole.user;
                
                return FadeInUp(
                  duration: const Duration(milliseconds: 400),
                  from: 20,
                  child: _ChatBubble(
                    message: message.text,
                    isUser: isUser,
                    isDark: isDark,
                    palette: palette,
                  ),
                );
              },
            ),
          ),

          // Input Bar
          _ChatInputBar(
            controller: _controller,
            onSend: _handleSend,
            isDark: isDark,
            palette: palette,
          ),
        ],
      ),
    );
  }

  void _showAIExplanation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('About Reliv AI'),
        content: Text(
          'Reliv AI is your personal health companion, '
          'powered by advanced language models to help with '
          'medication information, nutrition advice, and health insights. '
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

// WhatsApp-style Chat Bubble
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
    final bubbleColor = isUser
        ? (isDark ? AppColors.tealShimmer : AppColors.honolulu)
        : (isDark ? AppColors.navyTeal : palette.surface);

    final textColor = isUser
        ? AppColors.snow
        : palette.textPrimary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // AI accent indicator (left border)
          if (!isUser)
            Container(
              width: 3,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.robin.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          if (!isUser) const SizedBox(width: 8),
          
          // Message bubble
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
                // Subtle glow for user messages in dark mode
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
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Floating Pill Input Bar
class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isDark;
  final ColorPalette palette;

  const _ChatInputBar({
    required this.controller,
    required this.onSend,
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
          // Input field in pill container
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.navyTeal : AppColors.snow,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: (isDark ? AppColors.tealBreeze : AppColors.honolulu).withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: TextField(
                controller: controller,
                maxLines: null,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: TextStyle(
                  color: palette.textPrimary,
                  fontSize: 15,
                ),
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
          
          // Send button
          Material(
            color: isDark ? AppColors.tealShimmer : AppColors.honolulu,
            borderRadius: BorderRadius.circular(28),
            child: InkWell(
              onTap: onSend,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Icon(
                  Icons.arrow_upward_rounded,
                  color: AppColors.snow,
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

// Typing indicator with teal animation
class _TypingIndicator extends StatelessWidget {
  final bool isDark;
  final ColorPalette palette;

  const _TypingIndicator({
    required this.isDark,
    required this.palette,
  });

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
              color: AppColors.robin.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.navyTeal : palette.surface,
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

// Animated dot for typing indicator
class _DotAnimation extends StatefulWidget {
  final int delay;
  final bool isDark;

  const _DotAnimation({
    required this.delay,
    required this.isDark,
  });

  @override
  State<_DotAnimation> createState() => _DotAnimationState();
}

class _DotAnimationState extends State<_DotAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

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
          color: widget.isDark ? AppColors.tealBreeze : AppColors.robin,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
