import 'package:aplikasi_bahasa_inggris/pages/core/result_page.dart';
import 'package:aplikasi_bahasa_inggris/services/chat_with_bot_services.dart';
import 'package:aplikasi_bahasa_inggris/utils/bot_question.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_appbar.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatWithBotPage extends StatefulWidget {
  final String topic;
  const ChatWithBotPage({super.key, required this.topic});

  @override
  State<ChatWithBotPage> createState() => _ChatWitBotPageState();
}

class _ChatWitBotPageState extends State<ChatWithBotPage>
    with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();
  late List<String> _activeQuestionTopic;
  final List<Map<String, String>> _messages = [];
  int _currentQuestionIndex = 0;
  late AnimationController _micAnimationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setQuestionByTopic(widget.topic);
    _setupAnimations();
    askNextQuestion('');
  }

  void _setupAnimations() {
    _micAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _micAnimationController, curve: Curves.easeInOut),
    );

    _micAnimationController.repeat(reverse: true);
  }

  void _setQuestionByTopic(String topic) {
    switch (topic.toLowerCase()) {
      case 'introduction':
        _activeQuestionTopic = introductionTopic;
        break;

      default:
        _activeQuestionTopic = ['Sorry topic not found'];
    }
  }

  void addUserMessage(String text) {
    final currentTime = _getCurrentTime();
    setState(() {
      _messages.add({'message': text, 'role': 'user', 'time': currentTime});
    });
    _scrollToBottom();
  }

  void addBotMessage(String text) {
    final replyTime = _getCurrentTime();
    setState(() {
      _messages.add({'message': text, 'role': 'bot', 'time': replyTime});
    });
    _scrollToBottom();
  }

  void startChatFlow() {
    _chatService.startListening(
      onFinalResult: (userText) async {
        addUserMessage(userText);

        Future.delayed(const Duration(milliseconds: 500), () {
          askNextQuestion(userText);
        });
      },
    );
  }

  Future<void> saveConversationToSupabase() async {
    try {
      final supabase = Supabase.instance.client;

      final conversationData = {
        'topic': widget.topic,
        'messages': _messages,
        'created_at': DateTime.now().toIso8601String(),
      };

      await supabase.from('conversations').insert(conversationData);
      print('✅ Conversation saved to Supabase');
    } catch (e) {
      print('❌ Error saving conversation: $e');
    }
  }

  void askNextQuestion(String userAnswer) async {
    if (_currentQuestionIndex < _activeQuestionTopic.length) {
      final question = _activeQuestionTopic[_currentQuestionIndex];
      addBotMessage(question);
      _currentQuestionIndex++;
    } else {
      await saveConversationToSupabase();

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => SpeechResultPage(
                messages: List<Map<String, String>>.from(_messages),
                topic: widget.topic,
              ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _micAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: SharedAppbar(title: Text('Talksmart Bot')),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/pattern_bg.png'),
                repeat: ImageRepeat.repeat,
                opacity: 0.5,
              ),
            ),
          ),
          Column(
            children: [
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16.0),
                padding: const EdgeInsets.symmetric(
                  vertical: 12.0,
                  horizontal: 16.0,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade600, Colors.blue.shade700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Topic: ${widget.topic.toUpperCase()}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Question ${_currentQuestionIndex}/${_activeQuestionTopic.length}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  itemCount: _messages.length,
                  itemBuilder: (_, index) {
                    final message = _messages[index];
                    final isMe = message['role'] == 'user';
                    return _buildMessageBubble(message, isMe);
                  },
                ),
              ),

              Container(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    ValueListenableBuilder<String>(
                      valueListenable: _chatService.recognizedText,
                      builder: (context, text, _) {
                        if (text.isEmpty) return const SizedBox.shrink();
                        return Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16.0),
                          padding: const EdgeInsets.all(12.0),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Text(
                            text,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        );
                      },
                    ),

                    ValueListenableBuilder<bool>(
                      valueListenable: _chatService.isListening,
                      builder: (context, isListening, _) {
                        return GestureDetector(
                          onTap: startChatFlow,
                          child: AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale:
                                    isListening ? _pulseAnimation.value : 1.0,
                                child: Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors:
                                          isListening
                                              ? [
                                                Colors.red.shade400,
                                                Colors.red.shade600,
                                              ]
                                              : [
                                                Colors.blue.shade600,
                                                Colors.blue.shade800,
                                              ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: (isListening
                                                ? Colors.red
                                                : Colors.blue)
                                            .withOpacity(0.4),
                                        blurRadius: 20,
                                        spreadRadius: isListening ? 8 : 4,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    isListening ? Icons.mic : Icons.mic_none,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),

                    ValueListenableBuilder<bool>(
                      valueListenable: _chatService.isListening,
                      builder: (context, isListening, _) {
                        return Text(
                          isListening
                              ? 'Listening... Tap to stop'
                              : 'Tap to speak',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, String> message, bool isMe) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue.shade100,
              child: Icon(
                Icons.smart_toy,
                size: 16,
                color: Colors.blue.shade600,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              decoration: BoxDecoration(
                gradient:
                    isMe
                        ? LinearGradient(
                          colors: [Colors.blue.shade500, Colors.blue.shade600],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                        : null,
                color: isMe ? null : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['message']!,
                    style: TextStyle(
                      color: isMe ? Colors.white : Colors.black87,
                      fontSize: 15,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message['time']!,
                    style: TextStyle(
                      fontSize: 10,
                      color:
                          isMe
                              ? Colors.white.withOpacity(0.7)
                              : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.green.shade100,
              child: Icon(Icons.person, size: 16, color: Colors.green.shade600),
            ),
          ],
        ],
      ),
    );
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
