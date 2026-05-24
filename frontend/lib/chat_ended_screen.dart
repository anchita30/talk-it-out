import 'package:flutter/material.dart';

class ChatEndedScreen extends StatefulWidget {
  final List<String> topics;

  const ChatEndedScreen({
    super.key,
    this.topics = const ['Overwhelm', 'Work Stress', 'Support'],
  });

  @override
  State<ChatEndedScreen> createState() => _ChatEndedScreenState();
}

class _ChatEndedScreenState extends State<ChatEndedScreen> {
  bool? wouldTalkAgain;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9E3),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // ── Header with Close Button ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Chat Ended',
                        style: TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 42,
                          color: Color(0xFF2C2C2C),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // Navigate back to home/landing
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F0E1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFF2C2C2C),
                          width: 1.5,
                        ),
                      ),
                      child: const Text(
                        'Close',
                        style: TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 14,
                          color: Color(0xFF2C2C2C),
                        ),
                      ),
                    ),
                  ),
                ],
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
                      // ── Topics Section ──
                      const Text(
                        'Topics:',
                        style: TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 18,
                          color: Color(0xFF2C2C2C),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...widget.topics.map(
                        (topic) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            topic,
                            style: const TextStyle(
                              fontFamily: 'SouthKoreaScript',
                              fontSize: 16,
                              color: Color(0xFF5C5C5C),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── Would Talk Again Section ──
                      const Text(
                        'Would talk again?',
                        style: TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 18,
                          color: Color(0xFF2C2C2C),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Yes/No Buttons ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Yes Button
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                wouldTalkAgain = true;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: wouldTalkAgain == true
                                    ? const Color(0xFF7CB86B)
                                    : const Color(0xFF9ACD8A),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: wouldTalkAgain == true
                                      ? const Color(0xFF2C2C2C)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('😊', style: TextStyle(fontSize: 16)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Yes',
                                    style: TextStyle(
                                      fontFamily: 'SouthKoreaScript',
                                      fontSize: 14,
                                      color: Color(0xFF2C2C2C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // No Button
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                wouldTalkAgain = false;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: wouldTalkAgain == false
                                    ? const Color(0xFFCC6B6B)
                                    : const Color(0xFFE89090),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: wouldTalkAgain == false
                                      ? const Color(0xFF2C2C2C)
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('😔', style: TextStyle(fontSize: 16)),
                                  SizedBox(width: 6),
                                  Text(
                                    'No',
                                    style: TextStyle(
                                      fontFamily: 'SouthKoreaScript',
                                      fontSize: 14,
                                      color: Color(0xFF2C2C2C),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Find New Match Button ──
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate back to interest screen or finding screen
                      Navigator.popUntil(context, (route) => route.isFirst);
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
                      'Find new match',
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
