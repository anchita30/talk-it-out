import 'package:flutter/material.dart';
import 'services/backend_api.dart';
import 'spark_chat_screen.dart';

class SparkMatchScreen extends StatefulWidget {
  final String conversationId;
  final String currentUserId;
  final String matchedUserId;
  final String matchUsername;

  const SparkMatchScreen({
    super.key,
    required this.conversationId,
    required this.currentUserId,
    required this.matchedUserId,
    this.matchUsername = 'Anonymous User #234',
  });

  @override
  State<SparkMatchScreen> createState() => _SparkMatchScreenState();
}

class _SparkMatchScreenState extends State<SparkMatchScreen> {
  int selectedMinutes = 15; // Default 15 minutes
  bool _isStarting = false;

  Future<void> _startSparkChat() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      _isStarting = true;
    });

    try {
      final api = BackendApi.instance;
      await api.setSparkDuration(
        widget.conversationId,
        selectedMinutes,
      );
      await api.activateConversation(
        widget.conversationId,
      );

      if (!mounted) {
        return;
      }

      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (context) => SparkChatScreen(
            conversationId: widget.conversationId,
            currentUserId: widget.currentUserId,
            matchedUserId: widget.matchedUserId,
            matchUsername: widget.matchUsername,
            durationMinutes: selectedMinutes,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Unable to start Spark chat: ${e.toString()}',
          ),
        ),
      );
      setState(() {
        _isStarting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9E3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 32),

              // ── Title ──
              const Text(
                'Spark Time!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 42,
                  color: Color(0xFF2C2C2C),
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 32),

              // ── Main Card ──
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8DCEF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF7B6B8D),
                      width: 2.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ── Timer Display ──
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F0E6),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF7B6B8D),
                            width: 3,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$selectedMinutes:00',
                            style: const TextStyle(
                              fontFamily: 'SouthKoreaScript',
                              fontSize: 42,
                              color: Color(0xFF2C2C2C),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── Time Selection Buttons ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _TimeOptionButton(
                            minutes: 10,
                            isSelected: selectedMinutes == 10,
                            onTap: () => setState(() => selectedMinutes = 10),
                          ),
                          const SizedBox(width: 12),
                          _TimeOptionButton(
                            minutes: 15,
                            isSelected: selectedMinutes == 15,
                            onTap: () => setState(() => selectedMinutes = 15),
                          ),
                          const SizedBox(width: 12),
                          _TimeOptionButton(
                            minutes: 30,
                            isSelected: selectedMinutes == 30,
                            onTap: () => setState(() => selectedMinutes = 30),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Start Chat Button ──
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isStarting
                        ? null
                        : _startSparkChat,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C2C2C),
                      foregroundColor: const Color(0xFFFFF9E3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Start Spark Chat',
                      style: TextStyle(fontFamily: 'Brightwall', fontSize: 20),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Time Option Button Widget ──
class _TimeOptionButton extends StatelessWidget {
  final int minutes;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeOptionButton({
    required this.minutes,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7B6B8D) : const Color(0xFFF5F0E6),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF7B6B8D), width: 1.5),
        ),
        child: Text(
          '$minutes min',
          style: TextStyle(
            fontFamily: 'SouthKoreaScript',
            fontSize: 14,
            color: isSelected
                ? const Color(0xFFFFF9E3)
                : const Color(0xFF2C2C2C),
          ),
        ),
      ),
    );
  }
}
