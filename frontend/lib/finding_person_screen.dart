import 'package:flutter/material.dart';
import 'app_session.dart';
import 'services/backend_api.dart';
import 'found_match_screen.dart';
import 'models/backend_models.dart';
import 'spark_match_screen.dart';

class FindingPersonScreen extends StatefulWidget {
  final String selectedIntent;
  final String selectedMood;
  final List<String> selectedInterests;
  final bool isSpark;

  const FindingPersonScreen({
    super.key,
    required this.selectedIntent,
    this.selectedMood = 'NEUTRAL',
    this.selectedInterests = const [],
    this.isSpark = false,
  });

  @override
  State<FindingPersonScreen> createState() => _FindingPersonScreenState();
}

class _FindingPersonScreenState extends State<FindingPersonScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;
  bool _isFinding = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );

    _progressController.repeat(reverse: true);

    _findPersonOnBackend();
  }

  Future<void> _findPersonOnBackend() async {
    try {
      setState(() {
        _isFinding = true;
        _errorText = null;
      });

      final api = BackendApi.instance;
      final session = AppSession.instance;

      if (session.currentUserId == null) {
        final user = await api.createAnonymousUser();
        session.currentUserId = user.id;
      }

      final userId = session.currentUserId!;
      final backendIntent = BackendApi.mapIntentLabelToBackend(
        widget.selectedIntent,
      );

      await api.setIntent(userId, backendIntent);
      await api.setMood(userId, widget.selectedMood);

      for (final interest in widget.selectedInterests) {
        await api.addInterest(userId, interest);
      }

      session.currentIntent = backendIntent;
      session.currentMood = widget.selectedMood;
      session.currentInterests = List<String>.from(widget.selectedInterests);

      final AppUser match = await api.findMatch(userId);
      final conversation = await api.createConversation(userId, match.id);

      if (!mounted) {
        return;
      }

      if (widget.isSpark) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SparkMatchScreen(
              conversationId: conversation.id,
              currentUserId: userId,
              matchedUserId: match.id,
              matchUsername: match.anonymousName,
            ),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => FoundMatchScreen(
              conversationId: conversation.id,
              currentUserId: userId,
              matchedUserId: match.id,
              username: match.anonymousName,
              intent: match.intent,
              mood: match.mood,
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isFinding = false;
        _errorText = 'Could not find a match. ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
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
              const SizedBox(height: 16),

              // ── Close Button Row ──
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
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
                          fontSize: 16,
                          color: Color(0xFF2C2C2C),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ── Title ──
              const Text(
                'Finding your\nperson...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 42,
                  color: Color(0xFF2C2C2C),
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 40),

              // ── Central Card with Logo ──
              Expanded(
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8DCEF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF7B6B8D),
                      width: 2.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // ── Decorative Elements ──
                      // Top-left stars
                      const Positioned(
                        top: 30,
                        left: 25,
                        child: _DecorativeStar(
                          size: 20,
                          color: Color(0xFFE8B86D),
                        ),
                      ),
                      const Positioned(
                        top: 55,
                        left: 45,
                        child: _DecorativeStar(
                          size: 14,
                          color: Color(0xFFE8B86D),
                        ),
                      ),
                      const Positioned(
                        top: 80,
                        left: 20,
                        child: _DecorativeStar(
                          size: 12,
                          color: Color(0xFFE8B86D),
                        ),
                      ),

                      // Top-right hearts
                      const Positioned(
                        top: 40,
                        right: 35,
                        child: _DecorativeHeart(
                          size: 18,
                          color: Color(0xFFCC6B6B),
                        ),
                      ),
                      const Positioned(
                        top: 75,
                        right: 55,
                        child: _DecorativeHeart(
                          size: 14,
                          color: Color(0xFFCC6B6B),
                        ),
                      ),

                      // Bottom-left hearts
                      const Positioned(
                        bottom: 80,
                        left: 30,
                        child: _DecorativeHeart(
                          size: 16,
                          color: Color(0xFFCC6B6B),
                        ),
                      ),
                      const Positioned(
                        bottom: 50,
                        left: 55,
                        child: _DecorativeHeart(
                          size: 12,
                          color: Color(0xFFCC6B6B),
                        ),
                      ),

                      // Bottom-right stars
                      const Positioned(
                        bottom: 60,
                        right: 30,
                        child: _DecorativeStar(
                          size: 18,
                          color: Color(0xFFE8B86D),
                        ),
                      ),
                      const Positioned(
                        bottom: 35,
                        right: 55,
                        child: _DecorativeStar(
                          size: 14,
                          color: Color(0xFFE8B86D),
                        ),
                      ),
                      const Positioned(
                        bottom: 85,
                        right: 60,
                        child: _DecorativeStar(
                          size: 12,
                          color: Color(0xFFE8B86D),
                        ),
                      ),

                      // Small dots
                      const Positioned(
                        top: 100,
                        right: 40,
                        child: _DecorativeDot(
                          size: 8,
                          color: Color(0xFFF5F0E1),
                        ),
                      ),
                      const Positioned(
                        bottom: 100,
                        left: 45,
                        child: _DecorativeDot(
                          size: 6,
                          color: Color(0xFFF5F0E1),
                        ),
                      ),
                      const Positioned(
                        top: 120,
                        left: 60,
                        child: _DecorativeDot(
                          size: 6,
                          color: Color(0xFFF5F0E1),
                        ),
                      ),
                      const Positioned(
                        bottom: 120,
                        right: 45,
                        child: _DecorativeDot(
                          size: 8,
                          color: Color(0xFFF5F0E1),
                        ),
                      ),

                      // ── Central Logo Image ──
                      Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(
                            'assets/images/logo.jpg',
                            fit: BoxFit.contain,
                            width: 180,
                            height: 180,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // ── Animated Progress Bar ──
              if (_isFinding)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AnimatedBuilder(
                    animation: _progressAnimation,
                    builder: (context, child) {
                      return Container(
                        height: 16,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9D0E0),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFF7B6B8D),
                            width: 1.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _progressAnimation.value.clamp(
                                0.1,
                                1.0,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7B6B8D),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

              if (!_isFinding && _errorText != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        _errorText!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          fontSize: 18,
                          color: Color(0xFFCC6B6B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _findPersonOnBackend,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C2C2C),
                          foregroundColor: const Color(0xFFFFF9E3),
                        ),
                        child: const Text(
                          'Try again',
                          style: TextStyle(fontFamily: 'Brightwall'),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 60),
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
