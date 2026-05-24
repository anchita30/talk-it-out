import 'package:flutter/material.dart';
import 'finding_person_screen.dart';

class InterestScreen extends StatefulWidget {
  final String selectedIntent;
  final String selectedMood;

  const InterestScreen({
    super.key,
    required this.selectedIntent,
    required this.selectedMood,
  });

  @override
  State<InterestScreen> createState() => _InterestScreenState();
}

class _InterestScreenState extends State<InterestScreen> {
  List<String> selectedInterests = [];
  final TextEditingController _customInterestController =
      TextEditingController();

  final List<Map<String, dynamic>> interests = [
    {'label': 'Music', 'color': Color(0xFFFFD6E0)},
    {'label': 'Books', 'color': Color(0xFFD6E8FF)},
    {'label': 'Gaming', 'color': Color(0xFFD6FFE8)},
    {'label': 'Cooking', 'color': Color(0xFFFFEDD6)},
    {'label': 'Movies', 'color': Color(0xFFE8D6FF)},
    {'label': 'Gym', 'color': Color(0xFFD6FFF5)},
    {'label': 'Outdoors', 'color': Color(0xFFFFFFD6)},
    {'label': 'Art', 'color': Color(0xFFFFD6F5)},
  ];

  void _addCustomInterest() {
    final text = _customInterestController.text.trim();
    if (text.isNotEmpty && !selectedInterests.contains(text)) {
      setState(() {
        selectedInterests.add(text);
        _customInterestController.clear();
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),

              // ── Title ──
              const Center(
                child: Text(
                  'What\'s on your\nmind?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'SouthKoreaScript',
                    fontSize: 42,
                    color: Color(0xFF2C2C2C),
                    height: 1.2,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ── Interest Tags ──
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  // Default interests
                  ...interests.map((interest) {
                    final isSelected = selectedInterests.contains(
                      interest['label'],
                    );
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            selectedInterests.remove(interest['label']);
                          } else {
                            selectedInterests.add(interest['label']);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? interest['color']
                              : const Color(0xFFF0EDE4),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2C2C2C)
                                : const Color(0xFFCCCCCC),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          interest['label'],
                          style: TextStyle(
                            fontFamily: 'SouthKoreaScript',
                            fontSize: 16,
                            color: const Color(0xFF2C2C2C),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    );
                  }),

                  // Custom interests added by user
                  ...selectedInterests
                      .where((i) => !interests.any((d) => d['label'] == i))
                      .map(
                        (custom) => GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedInterests.remove(custom);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD6F5FF),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFF2C2C2C),
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  custom,
                                  style: const TextStyle(
                                    fontFamily: 'SouthKoreaScript',
                                    fontSize: 16,
                                    color: Color(0xFF2C2C2C),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.close,
                                  size: 14,
                                  color: Color(0xFF2C2C2C),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                ],
              ),

              const SizedBox(height: 32),

              // ── Add Custom Interest ──
              const Text(
                'Add your own interest:',
                style: TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 16,
                  color: Color(0xFF2C2C2C),
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customInterestController,
                      onSubmitted: (_) => _addCustomInterest(),
                      decoration: InputDecoration(
                        hintText: 'Type here...',
                        hintStyle: const TextStyle(
                          fontFamily: 'SouthKoreaScript',
                          color: Color(0xFFAAAAAA),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2C2C2C),
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFCCCCCC),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF2C2C2C),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _addCustomInterest,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C2C),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Color(0xFFFFF9E3),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // ── Find My Match Button ──
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: selectedInterests.isEmpty
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => FindingPersonScreen(
                                  selectedIntent: widget.selectedIntent,
                                  selectedMood: widget.selectedMood,
                                  selectedInterests: selectedInterests,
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Find my match',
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
