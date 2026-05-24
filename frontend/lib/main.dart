import 'package:flutter/material.dart';
import 'intent_screen.dart';

void main() {
  runApp(const TalkItOutApp());
}

class TalkItOutApp extends StatelessWidget {
  const TalkItOutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Talk It Out',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: const Color(0xFFFFF9E3)),
      home: const LandingScreen(),
    );
  }
}

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9E3),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(flex: 1),

              // ── Comic Strip Image ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/images/comic_strip.jpg',
                    fit: BoxFit.contain,
                    height: screenHeight * 0.45,
                  ),
                ),
              ),

              const Spacer(flex: 2),

              // ── App Title ──
              Text(
                'Talk it out',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'SouthKoreaScript',
                  fontSize: 52,
                  color: Color(0xFF2C2C2C),
                ),
              ),

              const Spacer(flex: 2),

              // ── Let's GO Button ──
              SizedBox(
                width: 160,
                height: 52,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const IntentScreen(),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C2C2C),
                    foregroundColor: const Color(0xFFFFF9E3),
                    side: const BorderSide(color: Color(0xFF2C2C2C), width: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Let's GO",
                    style: TextStyle(fontFamily: 'Brightwall', fontSize: 22),
                  ),
                ),
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
