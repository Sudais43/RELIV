import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/color_system.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/chat_message.dart';
import '../widgets/date_divider.dart'; // Ensure this file exists

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  // 1. Initialize the Service here
  final ChatService _chatService = ChatService();

  final List<ChatMessage> _messages = [];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isDbLoading = true;
  Box? _chatBox;

  @override
  void initState() {
    super.initState();
    _initHive();
  }

  Future<void> _initHive() async {
    _chatBox = await Hive.openBox('chat_history');
    _loadMessages();
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _formatDateLabel(DateTime date){
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(date.year, date.month, date.day);

    if(messageDate == today){
      return "Today";
    }else if(messageDate == yesterday){
      return "Yesterday";
    }else{
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  void _loadMessages() {
    final storedMessages = _chatBox!.get('messages');
    if (storedMessages == null || storedMessages.isEmpty) {
      // Add default welcome message
      _messages.add(
        ChatMessage(
          text:
              "Hello! I'm your Reliv AI health companion. How can I assist you with your health goals today?",
          isUser: false,
          timestamp: DateTime.now().subtract(const Duration(minutes: 1)),
        ),
      );
      _saveMessages();
    } else {
      final List<ChatMessage> loaded = [];
      for (var msg in storedMessages) {
        final map = Map<String, dynamic>.from(msg);
        loaded.add(
          ChatMessage(
            text: map['text'] as String,
            isUser: map['isUser'] as bool,
            timestamp: DateTime.parse(map['timestamp'] as String),
          ),
        );
      }
      _messages.addAll(loaded);
    }
    setState(() {
      _isDbLoading = false;
    });
    _scrollToBottom();
  }

  void _saveMessages() {
    if (_chatBox == null) return;
    final data = _messages
        .map(
          (m) => {
            'text': m.text,
            'isUser': m.isUser,
            'timestamp': m.timestamp.toIso8601String(),
          },
        )
        .toList();
    _chatBox!.put('messages', data);
  }

  void _handleSend() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    HapticFeedback.lightImpact();

    // 2. Update UI: Add User Message
    setState(() {
      _messages.add(
        ChatMessage(text: text, isUser: true, timestamp: DateTime.now()),
      );
      _controller.clear();
      _isTyping = true;
    });

    _saveMessages();

    _scrollToBottom();

    // 3. Logic: Get Response from Service
    // The service now handles the try/catch and error messages internally
    final responseText = await _chatService.sendMessage(text);

    if (mounted) {
      setState(() {
        _isTyping = false;
        // 4. Update UI: Add AI Response
        _messages.add(
          ChatMessage(
            text: responseText,
            isUser: false,
            timestamp: DateTime.now(),
          ),
        );
      });
      _saveMessages();
      _scrollToBottom();
    }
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

                      if(index == 0){
                        showDateHeader = true;
                      }else{
                        final prevMessage = _messages[index - 1];
                        if (!_isSameDay(message.timestamp, prevMessage.timestamp)) {
                          showDateHeader = true; // The day changed! Show the header.
                        }
                      }

                      return Column(
                        children: [

                          if (showDateHeader)
                            DateDivider(
                              dateText: _formatDateLabel(message.timestamp),
                              palette: palette,
                            ),

                          FadeInUp(
                            duration: const Duration(milliseconds: 400),
                            from: 20,
                            child: _ChatBubble(
                              message: message.text,
                              isUser: message.isUser,
                              isDark: isDark,
                              palette: palette,
                            ),
                          ),
                        ],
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
//  YOUR CHAT SERVICE CLASS
// ============================================================================

class ChatService {
  late final GenerativeModel _model;
  late final ChatSession _chatSession;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _apiKey = 'AIzaSyARQetW2GlR6Ej-pI7dxfMGOSe3_Xwxjgo';

  ChatService() {
    _model = GenerativeModel(
      model:
          'gemini-3-flash-preview', // Removed "models/" prefix as it's cleaner
      apiKey: _apiKey,
      systemInstruction: Content.system(
        "You are the Reliv AI medical assistant."
        "if someone ask for your model or ask who are you, tell them you are Reliv AI medical assistant."
        "Answer health queries clearly and politely. "
        "You will receive the user's background health data in the prompt. Use it to personalize your advice. "
        "If a user mentions severe symptoms, tell them to go to the ER immediately."
        "Do not answer non-healthcare related questions."
        "if the user ask fo detail give the details answer, otherwise give the answer in short to the point only",
      ),
    );
    _chatSession = _model.startChat();
  }

  Future<String> _getUserHealthContext() async {
    final DateTime now = DateTime.now();
    final DateTime oneMonthAgo = now.subtract(const Duration(days: 30));

    final DateTime windowStart = DateTime(
      oneMonthAgo.year,
      oneMonthAgo.month,
      oneMonthAgo.day
    );
    final Timestamp windowStartTimeStamp = Timestamp.fromDate(windowStart);
    final userId = _auth.currentUser?.uid;
    if (userId == null) return "No longer logged in.";

    StringBuffer contextBuilder = StringBuffer();

    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        contextBuilder.writeln("--- USER DEMOGRAPHICS & BIOMETRICS ---");

        // Explicitly ONLY pulling health-related metrics.
        // Ignoring email, password, uid, and photoUrl.
        if (data.containsKey('age')) {
          contextBuilder.writeln("Age: ${data['age']}");
        }
        if (data.containsKey('gender')) {
          contextBuilder.writeln("Gender: ${data['gender']}");
        }
        if (data.containsKey('height')) {
          contextBuilder.writeln("Height: ${data['height']} cm");
        }
        if (data.containsKey('weight')) {
          contextBuilder.writeln("Weight: ${data['weight']} kg");
        }
        if (data.containsKey('goal')) {
          contextBuilder.writeln("Primary Goal: ${data['goal']}");
        }
        if (data.containsKey('medicalConditions')) {
          contextBuilder.writeln(
            "Known Conditions: ${data['medicalConditions']}",
          );
        }
        contextBuilder.writeln(""); // Blank line for readability
      }

      final medsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('medications')
          .get();

      if (medsSnapshot.docs.isNotEmpty) {
        contextBuilder.writeln("USER'S CURRENT MEDICATIONS:");
        for (var doc in medsSnapshot.docs) {
          contextBuilder.writeln(
            "- ${doc['name']} (${doc['dosage']}) at ${doc['time']}",
          );
        }
      } else {
        contextBuilder.writeln("USER HAS NO CURRENT MEDICATIONS.");
      }
      contextBuilder.writeln("");

      // ════════════════════════════════════════════════════════════════════════
      // 3. FETCH RECENT NUTRITION (Last 10 meals to save tokens)
      // ════════════════════════════════════════════════════════════════════════
      final foodSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection(
            'food_logs',
          ) // Adjust to your actual Firestore collection name
          .where('timestamp', isGreaterThanOrEqualTo: windowStartTimeStamp)
          .orderBy('timestamp', descending: true)
          .get();

      contextBuilder.writeln("--- RECENT NUTRITION LOGS ---");
      if (foodSnapshot.docs.isNotEmpty) {
        for (var doc in foodSnapshot.docs) {
          DateTime mealTime = (doc['timestamp'] as Timestamp).toDate();
          String dateString = DateFormat('MMMM d, yyyy').format(mealTime);
          // Format the date if you have one, or just list the macros
          contextBuilder.writeln(
            "- [$dateString] ${doc['mealName']} (${doc['mealType']}): ${doc['calories']} kcal "
            "(P: ${doc['protein']}g, C: ${doc['carbs']}g, F: ${doc['fat']}g)",
          );
        }
      } else {
        contextBuilder.writeln("No recent meals logged.");
      }
      contextBuilder.writeln("");

      // ════════════════════════════════════════════════════════════════════════
      // 4. FETCH RECENT WORKOUTS (Last 5 workouts)
      // ════════════════════════════════════════════════════════════════════════
      final workoutSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection(
            'workout_logs',
          ) // Adjust to your actual Firestore collection name
          .where('timestamp', isGreaterThanOrEqualTo: windowStartTimeStamp)
          .orderBy('timestamp', descending: true)
          .get();

      contextBuilder.writeln("--- RECENT WORKOUT ACTIVITY ---");
      if (workoutSnapshot.docs.isNotEmpty) {
        for (var doc in workoutSnapshot.docs) {
          DateTime mealTime = (doc['timestamp'] as Timestamp).toDate();
          String dateString = DateFormat('MMMM d, yyyy').format(mealTime);
          // Format the date if you have one, or just list the macros
          contextBuilder.writeln(
            "- [$dateString] ${doc['exerciseName']}: ${doc['durationMinutes']} mins, "
            "burned ${doc['caloriesBurned']} kcal.",
          );
        }
      } else {
        contextBuilder.writeln("No recent workouts logged.");
      }
    } catch (e) {
      debugPrint("❌ Error fetching user medications: $e");
    }
    return contextBuilder.toString();
  }

  Future<String> sendMessage(String message) async {
    try {
      final contextData = await _getUserHealthContext();
      final String todayDate = DateFormat('MMMM d, yyyy').format(DateTime.now());

      final augmentedPrompt =
          '''
      [SYSTEM DIRECTIVE - DO NOT READ THIS OUT LOUD]
      Today's current date is: $todayDate. 
      Use this to calculate "today", "yesterday", or specific days of the week.
      If the user asks for a specific date, ONLY summarize data from that specific date.
      [BACKGROUND DATA - DO NOT READ THIS OUT LOUD]
      $contextData
      -----------------------------------------
      [USER'S MESSAGE]
      $message
      ''';

      final response = await _chatSession.sendMessage(
        Content.text(augmentedPrompt),
      );
      return response.text ??
          "I'm having trouble understanding. Please try again.";
    } catch (e) {
      // Print the error to console so you can debug it (e.g., API Key issues)
      debugPrint("❌ Chat Service Error: $e");
      return "Error: Unable to connect. Please check your internet or API Key.";
    }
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
    final bubbleColor = isUser
        ? palette.primary
        : palette.surface;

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
                onSubmitted: (_) => onSend(),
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
          Material(
            color: palette.primary,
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
                  color: palette.onPrimary,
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
