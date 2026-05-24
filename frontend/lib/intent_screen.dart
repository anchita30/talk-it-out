import 'package:flutter/material.dart';
import 'app_session.dart';
import 'services/backend_api.dart';
import 'mood_screen.dart';
import 'finding_person_screen.dart';

class IntentScreen extends StatefulWidget {
  const IntentScreen({super.key});

  @override
  State<IntentScreen> createState() => _IntentScreenState();
}

class _IntentScreenState extends State<IntentScreen> {
  String? selectedIntent;

  final List<Map<String, dynamic>> intents = [
    {
      'label': 'Dating',
      'color': Color(0xFFCCA0D8),
      'icon': '💝',
    },
    {
      'label': 'Friends',
      'color': Color(0xFFBBD8A7),
      'icon': '👥',
    },
    {
      'label': 'Soul Talk',
      'color': Color(0xFFFFCEE6),
      'icon': '💭',
    },
    {
      'label': '3AM',
      'color': Color(0xFF6D88AB),
      'icon': '🌙',
    },
    {
      'label': 'Vent Mode',
      'color': Color(0xFFE19292),
      'icon': '💨',
    },
    {
      'label': 'Spark',
      'color': Color(0xFFE89D50),
      'icon': '💡',
    },
  ];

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
                'Choose your\nintent',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 42,
                  color: Color(0xFF2C2C2C),
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 32),

              // ── Intent Grid ──
              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: intents.length,
                  itemBuilder: (context, index) {
                    final intent = intents[index];
                    final isSelected = selectedIntent == intent['label'];

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedIntent = intent['label'];
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: intent['color'],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2C2C2C)
                                : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              intent['icon'],
                              style: const TextStyle(fontSize: 32),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              intent['label'],
                              style: const TextStyle(
                                fontFamily: 'SouthKoreaScript',
                                fontSize: 16,
                                color: Color(0xFF2C2C2C),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // ── Next Button ──
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: SizedBox(
                  width: 160,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: selectedIntent == null
                                  ? null
                                  : () {
                                      final selected = selectedIntent!;
                                      AppSession.instance.currentIntent =
                                          BackendApi.mapIntentLabelToBackend(
                                            selected,
                                          );

                                      if (selectedIntent == 'Spark') {
                                        // Spark: Skip mood/interest, go directly to finding match
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => FindingPersonScreen(
                                              selectedIntent: selected,
                                              selectedMood: 'NEUTRAL',
                                              selectedInterests: const [],
                                              isSpark: true,
                                            ),
                                          ),
                                        );
                                      } else {
                                        // Other intents: Go to mood screen
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => MoodScreen(
                                              selectedIntent: selected,
                                            ),
                                          ),
                                        );
                                      }
                                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C2C2C),
                      disabledBackgroundColor:
                          const Color(0xFF2C2C2C).withValues(alpha: 0.4),
                      foregroundColor: const Color(0xFFFFF9E3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(
                        fontFamily: 'Brightwall',
                        fontSize: 22,
                      ),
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