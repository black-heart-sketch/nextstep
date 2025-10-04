import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:nextstep/api/subjectmark/controller.dart';
import 'package:nextstep/api/subjectmark/model.dart' as subject_mark;
import 'package:flutter_animate/flutter_animate.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  bool _showQuickActions = true;
  late final SubjectMarkController _subjectMarkController;
  late final GenerativeModel _model;
  late final ChatSession _chat;
  late AnimationController _fabController;

  final List<QuickAction> _quickActions = [
    QuickAction(
      icon: Icons.auto_graph,
      label: "Analyze Performance",
      prompt: "Analyze my marks and suggest career options",
      color: Colors.purple,
    ),
    QuickAction(
      icon: Icons.lightbulb_outline,
      label: "Study Tips",
      prompt: "Give me effective study tips for better grades",
      color: Colors.orange,
    ),
    QuickAction(
      icon: Icons.trending_up,
      label: "Improvement Plan",
      prompt: "How can I improve my weak subjects?",
      color: Colors.green,
    ),
    QuickAction(
      icon: Icons.school,
      label: "Career Paths",
      prompt: "What career paths suit my strengths?",
      color: Colors.blue,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _subjectMarkController = SubjectMarkController();
    _model = GenerativeModel(
      model: 'models/gemini-2.5-flash-lite',
      apiKey: 'AIzaSyBFqLLa_dV8qL6Yb9kU470r6BN0Et4waRw',
    );
    _chat = _model.startChat();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _initializeChat();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _addMessage(
      "👋 **Hello! I'm your AI Career Advisor.**\n\nI can help you with:\n• 📊 Academic performance analysis\n• 🎯 Career path suggestions\n• 📚 Study strategies\n• 💡 Subject improvement tips\n\nTap a quick action below or ask me anything!",
      isUser: false,
    );
  }

  void _addMessage(String text, {required bool isUser}) {
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: isUser,
        timestamp: DateTime.now(),
      ));
      if (_messages.length > 1) _showQuickActions = false;
    });
    _scrollToBottom();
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

  Future<void> _sendMessage({String? customPrompt}) async {
    final text = customPrompt ?? _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      if (customPrompt == null) _messageController.clear();
      _isLoading = true;
      _addMessage(text, isUser: true);
    });

    // Haptic feedback simulation
    _fabController.forward().then((_) => _fabController.reverse());

    try {
      String responseText = '';
      if (text.toLowerCase().contains('analyze my marks') ||
          text.toLowerCase().contains('suggest career') ||
          text.toLowerCase().contains('career advice') ||
          text.toLowerCase().contains('performance')) {
        final marks = await _subjectMarkController.getSubjectMarks();
        if (marks.isEmpty) {
          responseText = "⚠️ **No marks found!**\n\nPlease add your subject marks in the Settings section first. Once added, I'll provide a detailed analysis of your academic performance.";
        } else {
          final prompt = _buildCareerAnalysisPrompt(marks);
          final response = await _model.generateContent([Content.text(prompt)]);
          responseText = response.text ?? '⚠️ Could not generate a response. Please try again.';
        }
      } else {
        final response = await _chat.sendMessage(Content.text(text));
        responseText = response.text ?? '⚠️ Could not generate a response. Please try again.';
      }

      await Future.delayed(const Duration(milliseconds: 500)); // Simulate thinking
      _addMessage(responseText, isUser: false);
    } catch (e) {
      _addMessage("❌ **Oops! Something went wrong.**\n\n${e.toString()}", isUser: false);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _buildCareerAnalysisPrompt(List<subject_mark.SubjectMark> marks) {
    final subjects = marks.map((m) => '${m.name}: ${m.mark}%').join('\n');
    return '''
Analyze the following academic performance and provide comprehensive career guidance:

📊 Student's Marks:
$subjects

Please provide:
1. **Strengths Analysis**: Identify top-performing subjects and natural talents
2. **Areas for Growth**: Note subjects needing attention
3. **Career Recommendations**: Suggest 5 potential career paths with brief explanations
4. **Action Plan**: Practical steps to improve weaker areas
5. **Study Strategy**: Personalized tips based on this performance profile

Use emojis and format the response in clear sections with markdown formatting for better readability.
''';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.blue[700]!, Colors.blue[500]!],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.psychology_alt, size: 24),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
                .shimmer(duration: 2000.ms)
                .then()
                .shake(duration: 500.ms, delay: 2000.ms),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("AI Career Advisor", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Always here to help", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w300)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _clearChat,
            tooltip: "New conversation",
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: _messages.length + (_isLoading ? 1 : 0) + (_showQuickActions ? 1 : 0),
              itemBuilder: (context, index) {
                if (_showQuickActions && index == _messages.length + (_isLoading ? 1 : 0)) {
                  return _buildQuickActions();
                }
                if (_isLoading && index == _messages.length) {
                  return _buildTypingIndicator();
                }
                final message = _messages[index];
                return _buildMessageBubble(message, index);
              },
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 12),
            child: Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickActions.asMap().entries.map((entry) {
              final index = entry.key;
              final action = entry.value;
              return _buildQuickActionChip(action, index);
            }).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _buildQuickActionChip(QuickAction action, int index) {
    return InkWell(
      onTap: () => _sendMessage(customPrompt: action.prompt),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [action.color.withOpacity(0.1), action.color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: action.color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(action.icon, color: action.color, size: 20),
            const SizedBox(width: 8),
            Text(
              action.label,
              style: TextStyle(
                color: action.color.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: (100 * index).ms).fadeIn(duration: 400.ms).scale(begin: const Offset(0.8, 0.8));
  }

  Widget _buildMessageBubble(ChatMessage message, int index) {
    final isUser = message.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser)
            Container(
              margin: const EdgeInsets.only(right: 8, top: 4),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.blue[100],
                child: Icon(Icons.smart_toy, color: Colors.blue[700], size: 22),
              ),
            ).animate().scale(delay: 100.ms, duration: 300.ms).then().shimmer(delay: 500.ms, duration: 1000.ms),
          Flexible(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isUser
                    ? LinearGradient(
                        colors: [Colors.blue[600]!, Colors.blue[500]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Colors.white, Colors.white],
                      ),
                boxShadow: [
                  BoxShadow(
                    color: isUser ? Colors.blue.withOpacity(0.3) : Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MarkdownBody(
                    data: message.text,
                    styleSheet: MarkdownStyleSheet(
                      p: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 15,
                        height: 1.4,
                      ),
                      strong: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      listBullet: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 10,
                      color: isUser ? Colors.white70 : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms).slideX(
                  begin: isUser ? 0.2 : -0.2,
                  end: 0,
                  duration: 400.ms,
                  curve: Curves.easeOutCubic,
                ),
          ),
          if (isUser)
            Container(
              margin: const EdgeInsets.only(left: 8, top: 4),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: Colors.green[100],
                child: Icon(Icons.person, color: Colors.green[700], size: 22),
              ),
            ).animate().scale(delay: 100.ms, duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.blue[100],
              child: Icon(Icons.smart_toy, color: Colors.blue[700], size: 22),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                const SizedBox(width: 4),
                _buildDot(1),
                const SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    ).animate(onPlay: (c) => c.repeat()).fadeIn(duration: 400.ms);
  }

  Widget _buildDot(int index) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.blue[400],
        shape: BoxShape.circle,
      ),
    ).animate(onPlay: (c) => c.repeat()).scale(
          delay: (200 * index).ms,
          duration: 600.ms,
          begin: const Offset(0.5, 0.5),
          end: const Offset(1.2, 1.2),
        );
  }

  Widget _buildMessageInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            hintText: "Ask me anything...",
                            border: InputBorder.none,
                            hintStyle: TextStyle(fontSize: 15),
                          ),
                          minLines: 1,
                          maxLines: 4,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.emoji_emotions_outlined, color: Colors.grey[600]),
                        onPressed: () {},
                        tooltip: "Emoji (coming soon)",
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ScaleTransition(
                scale: Tween<double>(begin: 1.0, end: 0.9).animate(_fabController),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[600]!, Colors.blue[400]!],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isLoading ? Icons.stop_circle_outlined : Icons.send_rounded,
                      color: Colors.white,
                    ),
                    onPressed: _isLoading ? null : () => _sendMessage(),
                    tooltip: "Send message",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Start New Conversation?"),
        content: const Text("This will clear all messages in the current chat."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
                _showQuickActions = true;
                _chat = _model.startChat(); // Create new chat session
              });
              _initializeChat();
            },
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour:$minute";
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class QuickAction {
  final IconData icon;
  final String label;
  final String prompt;
  final Color color;

  const QuickAction({
    required this.icon,
    required this.label,
    required this.prompt,
    required this.color,
  });
}