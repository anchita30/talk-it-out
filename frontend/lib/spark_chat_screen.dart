import 'dart:async';

import 'package:flutter/material.dart';

import 'chat_ended_screen.dart';
import 'models/backend_models.dart';
import 'services/backend_api.dart';
import 'services/chat_socket_service.dart';

class SparkChatScreen extends StatefulWidget {
  final String conversationId;
  final String currentUserId;
  final String matchedUserId;
  final String matchUsername;
  final int durationMinutes;

  const SparkChatScreen({
    super.key,
    required this.conversationId,
    required this.currentUserId,
    required this.matchedUserId,
    this.matchUsername = 'Anonymous User #234',
    this.durationMinutes = 15,
  });

  @override
  State<SparkChatScreen> createState() => _SparkChatScreenState();
}

class _SparkChatScreenState extends State<SparkChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late int _remainingSeconds;
  Timer? _timer;
  bool _timeUp = false;
  bool _isLoading = true;

  final List<AppMessage> _messages = [];
  final List<String> _quickReplies = ['Hey!', 'Nice to meet you', 'How\'s your day?'];

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.durationMinutes * 60;
    _startTimer();
    _loadMessages();
    _connectSocket();
  }

  Future<void> _loadMessages() async {
    try {
      final messages = await BackendApi.instance.getMessages(widget.conversationId);
      if (!mounted) {
        return;
      }

      setState(() {
        _messages
          ..clear()
          ..addAll(messages);
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load messages: ${e.toString()}')),
      );
    }
  }

  void _connectSocket() {
    ChatSocketService.instance.connect(
      baseHttpUrl: BackendApi.instance.baseUrl,
      conversationId: widget.conversationId,
      onMessage: (incoming) {
        if (!mounted) {
          return;
        }

        final alreadyExists = _messages.any((m) {
          if (incoming.id.isNotEmpty && m.id == incoming.id) {
            return true;
          }
          return m.senderId == incoming.senderId && m.content == incoming.content;
        });

        if (alreadyExists) {
          return;
        }

        setState(() {
          _messages.add(incoming);
        });
        _scrollToBottom();
      },
      onError: (error) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Socket issue: $error')),
        );
      },
    );
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
      } else {
        _timer?.cancel();
        setState(() {
          _timeUp = true;
        });
        _showTimeUpDialog();
      }
    });
  }

  void _showTimeUpDialog() {
    final navigator = Navigator.of(context);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFF9E3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF7B6B8D), width: 2),
        ),
        title: const Text(
          'Time\'s up!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'SouthKoreaScript',
            fontSize: 28,
            color: Color(0xFF2C2C2C),
          ),
        ),
        content: const Text(
          'Your Spark chat has ended.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'SouthKoreaScript',
            fontSize: 16,
            color: Color(0xFF5C5C5C),
          ),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () async {
                navigator.pop();
                try {
                  await BackendApi.instance.endConversation(widget.conversationId);
                } catch (_) {}

                if (!mounted) {
                  return;
                }

                navigator.pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const ChatEndedScreen(topics: ['Spark Connection']),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2C2C2C),
                foregroundColor: const Color(0xFFFFF9E3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(fontFamily: 'Brightwall', fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _sendMessage(String text) async {
    if (_timeUp) {
      return;
    }

    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }

    _messageController.clear();

    if (ChatSocketService.instance.isConnected) {
      ChatSocketService.instance.sendMessage(
        conversationId: widget.conversationId,
        senderId: widget.currentUserId,
        content: trimmed,
      );
      return;
    }

    try {
      final sent = await BackendApi.instance.sendMessage(
        widget.conversationId,
        widget.currentUserId,
        trimmed,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _messages.add(sent);
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send message: ${e.toString()}')),
      );
    }
  }

  void _showEndChatDialog() {
    final navigator = Navigator.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFF9E3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2C2C2C), width: 2),
        ),
        title: const Text(
          'End Spark Chat?',
          style: TextStyle(
            fontFamily: 'SouthKoreaScript',
            fontSize: 24,
            color: Color(0xFF2C2C2C),
          ),
        ),
        content: const Text(
          'Are you sure you want to end this Spark conversation early?',
          style: TextStyle(
            fontFamily: 'SouthKoreaScript',
            fontSize: 16,
            color: Color(0xFF5C5C5C),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'SouthKoreaScript',
                fontSize: 16,
                color: Color(0xFF5C5C5C),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              navigator.pop();
              try {
                await BackendApi.instance.endConversation(widget.conversationId);
              } catch (_) {}

              if (!mounted) {
                return;
              }

              navigator.pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const ChatEndedScreen(topics: ['Spark Connection']),
                ),
              );
            },
            child: const Text(
              'End Chat',
              style: TextStyle(
                fontFamily: 'SouthKoreaScript',
                fontSize: 16,
                color: Color(0xFFCC6B6B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    ChatSocketService.instance.disconnect();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9E3),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF9E3),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFE0D8C8), width: 1),
                ),
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0EBE0),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Color(0xFF2C2C2C),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.matchUsername,
                          style: const TextStyle(
                            fontFamily: 'SouthKoreaScript',
                            fontSize: 18,
                            color: Color(0xFF2C2C2C),
                          ),
                        ),
                        const Text(
                          '⚡ Spark Chat',
                          style: TextStyle(
                            fontFamily: 'SouthKoreaScript',
                            fontSize: 12,
                            color: Color(0xFFE89D50),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _remainingSeconds <= 60
                          ? const Color(0xFFFFE0E0)
                          : const Color(0xFFE8DCEF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _remainingSeconds <= 60
                            ? const Color(0xFFCC6B6B)
                            : const Color(0xFF7B6B8D),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.timer,
                          size: 16,
                          color: _remainingSeconds <= 60
                              ? const Color(0xFFCC6B6B)
                              : const Color(0xFF7B6B8D),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(_remainingSeconds),
                          style: TextStyle(
                            fontFamily: 'SouthKoreaScript',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _remainingSeconds <= 60
                                ? const Color(0xFFCC6B6B)
                                : const Color(0xFF2C2C2C),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0E6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFD0C8B8),
                    width: 1.5,
                  ),
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _messages.isEmpty
                        ? const Center(
                            child: Text(
                              'Say hello! ⚡',
                              style: TextStyle(
                                fontFamily: 'SouthKoreaScript',
                                fontSize: 18,
                                color: Color(0xFFAAAAAA),
                              ),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            itemCount: _messages.length,
                            itemBuilder: (context, index) {
                              final message = _messages[index];
                              return _ChatBubble(
                                text: message.content,
                                isMe: message.senderId == widget.currentUserId,
                              );
                            },
                          ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _quickReplies.map((reply) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _sendMessage(reply),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0EBE0),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFFD0C8B8),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          reply,
                          style: const TextStyle(
                            fontFamily: 'CherryBombOne',
                            fontSize: 13,
                            color: Color(0xFF2C2C2C),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFFD0C8B8),
                          width: 1.5,
                        ),
                      ),
                      child: TextField(
                        controller: _messageController,
                        onSubmitted: _sendMessage,
                        enabled: !_timeUp,
                        decoration: const InputDecoration(
                          hintText: 'Message',
                          hintStyle: TextStyle(
                            fontFamily: 'CherryBombOne',
                            color: Color(0xFFAAAAAA),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        style: const TextStyle(
                          fontFamily: 'CherryBombOne',
                          fontSize: 16,
                          color: Color(0xFF2C2C2C),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _sendMessage(_messageController.text),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C2C),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.send,
                        color: Color(0xFFFFF9E3),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _showEndChatDialog,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text(
                  'End Chat',
                  style: TextStyle(
                    fontFamily: 'SouthKoreaScript',
                    fontSize: 18,
                    color: Color(0xFF2C2C2C),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool isMe;

  const _ChatBubble({required this.text, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.6,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isMe ? const Color(0xFFE8E0D0) : const Color(0xFFE8DCEF),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: isMe ? const Radius.circular(18) : const Radius.circular(4),
                bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(18),
              ),
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'CherryBombOne',
                fontSize: 15,
                color: Color(0xFF2C2C2C),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
