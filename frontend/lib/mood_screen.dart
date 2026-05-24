import 'package:flutter/material.dart';
import 'interest_screen.dart';

class MoodScreen extends StatefulWidget {
  final String selectedIntent;

  const MoodScreen({super.key, required this.selectedIntent});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  String? selectedMood;

  final List<Map<String, dynamic>> moods = [
    {
      'label': 'Happy',
      'value': 'HAPPY',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_happy.jpg',
    },
    {
      'label': 'Excited',
      'value': 'EXCITED',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_excited.jpg',
    },
    {
      'label': 'Curious',
      'value': 'CURIOUS',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_curious.jpg',
    },
    {
      'label': 'Sad',
      'value': 'SAD',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_sad.jpg',
    },
    {
      'label': 'Lonely',
      'value': 'LONELY',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_lonely.jpg',
    },
    {
      'label': 'Stressed',
      'value': 'STRESSED',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_stressed.jpg',
    },
    {
      'label': 'Anxious',
      'value': 'ANXIOUS',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_anxious.jpg',
    },
    {
      'label': 'Burnt Out',
      'value': 'BURNT_OUT',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_burnt_out.jpg',
    },
    {
      'label': 'Depressed',
      'value': 'DEPRESSED',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_depressed.jpg',
    },
    {
      'label': 'Neutral',
      'value': 'NEUTRAL',
      'color': Color(0xFFC7A374),
      'image': 'assets/images/mood_neutral.jpg',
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
                'Tell us how\nyou\'re feeling',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 42,
                  color: Color(0xFF2C2C2C),
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 24),

              // ── Mood Grid ──
              Expanded(
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: moods.length,
                  itemBuilder: (context, index) {
                    final mood = moods[index];
                    final isSelected = selectedMood == mood['value'];

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedMood = mood['value'];
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: mood['color'],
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
                                  ),
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // ── Mood Image ──
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(6.0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(
                                    mood['image'],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                              ),
                            ),

                            // ── Mood Label ──
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: 8.0,
                                top: 4.0,
                              ),
                              child: Text(
                                mood['label'],
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontFamily: 'SouthKoreaScript',
                                  fontSize: 14,
                                  color: Color(0xFF2C2C2C),
                                  fontWeight: FontWeight.bold,
                                ),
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
                padding: const EdgeInsets.only(bottom: 40.0, top: 16.0),
                child: SizedBox(
                  width: 160,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: selectedMood == null
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => InterestScreen(
                                  selectedIntent: widget.selectedIntent,
                                  selectedMood: selectedMood!,
                                ),
                              ),
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C2C2C),
                      disabledBackgroundColor: const Color(
                        0xFF2C2C2C,
                      ).withValues(alpha: 0.4),
                      foregroundColor: const Color(0xFFFFF9E3),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Next',
                      style: TextStyle(fontFamily: 'Brightwall', fontSize: 22),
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
