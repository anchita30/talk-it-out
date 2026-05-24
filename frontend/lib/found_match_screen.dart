import 'package:flutter/material.dart';
import 'chat_screen.dart';

class FoundMatchScreen extends StatelessWidget {
  final String conversationId;
  final String currentUserId;
  final String matchedUserId;
  final String username;
  final String intent; // Dating, Friends, Soul Talk, 3AM, Vent Mode, Spark
  final String mood; // Happy, Excited, Curious, Sad, Lonely, Stressed, Anxious, Burnt Out, Depressed, Neutral

  const FoundMatchScreen({
    super.key,
    required this.conversationId,
    required this.currentUserId,
    required this.matchedUserId,
    this.username = 'Anonymous User #234',
    this.intent = 'Soul Talk',
    this.mood = 'Curious',
  });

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
                'Found a Match!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 42,
                  color: Color(0xFF2C2C2C),
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 32),

              // ── Match Card ──
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F0E6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF7B6B8D),
                      width: 2.5,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ── Avatar with Decorations ──
                      Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Avatar container
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8E0D8),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFD0C8C0),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 80,
                              color: Color(0xFFB0A8A0),
                            ),
                          ),

                          // Decorative elements around avatar
                          // Top-left star
                          const Positioned(
                            top: -15,
                            left: -20,
                            child: _DecorativeStar(
                              size: 22,
                              color: Color(0xFFE8B86D),
                            ),
                          ),
                          // Top-right heart
                          const Positioned(
                            top: -10,
                            right: -25,
                            child: _DecorativeHeart(
                              size: 20,
                              color: Color(0xFFCC6B6B),
                            ),
                          ),
                          // Bottom-left chat bubble
                          const Positioned(
                            bottom: -5,
                            left: -30,
                            child: _ChatBubble(
                              size: 24,
                              color: Color(0xFF7B6B8D),
                            ),
                          ),
                          // Bottom-right star
                          const Positioned(
                            bottom: -12,
                            right: -18,
                            child: _DecorativeStar(
                              size: 18,
                              color: Color(0xFFE8B86D),
                            ),
                          ),
                          // Small dots
                          const Positioned(
                            top: 10,
                            right: -35,
                            child: _DecorativeDot(
                              size: 8,
                              color: Color(0xFFD0C8C0),
                            ),
                          ),
                          const Positioned(
                            bottom: 20,
                            left: -35,
                            child: _DecorativeDot(
                              size: 6,
                              color: Color(0xFFD0C8C0),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      // ── Username ──
                      Text(
                        username,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 22,
                          color: Color(0xFF2C2C2C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Intent ──
                      Text(
                        'Their Intent: $intent',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 16,
                          color: Color(0xFF5C5C5C),
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ── Mood ──
                      Text(
                        'Their Mood: $mood',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 16,
                          color: Color(0xFF5C5C5C),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Start Chatting Button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          conversationId: conversationId,
                          currentUserId: currentUserId,
                          matchedUserId: matchedUserId,
                          matchUsername: username,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C2C2C),
                    foregroundColor: const Color(0xFFFFF9E3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Start chatting',
                    style: TextStyle(fontFamily: 'Brightwall', fontSize: 20),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ── Skip Button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C2C2C),
                    foregroundColor: const Color(0xFFFFF9E3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(fontFamily: 'Brightwall', fontSize: 20),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Decorative Star Widget ──
class _DecorativeStar extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeStar({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.star, size: size, color: color);
  }
}

// ── Decorative Heart Widget ──
class _DecorativeHeart extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeHeart({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.favorite, size: size, color: color);
  }
}

// ── Decorative Dot Widget ──
class _DecorativeDot extends StatelessWidget {
  final double size;
  final Color color;

  const _DecorativeDot({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

// ── Chat Bubble Widget ──
class _ChatBubble extends StatelessWidget {
  final double size;
  final Color color;

  const _ChatBubble({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.chat_bubble, size: size, color: color);
  }
}
