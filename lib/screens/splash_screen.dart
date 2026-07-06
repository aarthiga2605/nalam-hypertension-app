import 'dart:async';
import 'package:flutter/material.dart';

import '../constants/colors.dart';
import 'navigation_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends State<SplashScreen> {

  double progress = 0;

  @override
  void initState() {
    super.initState();
    startLoading();
  }

  void startLoading() {
    Timer.periodic(
      const Duration(milliseconds: 50),
      (timer) {
        setState(() {
          progress += 0.02;
        });

        if (progress >= 1) {
          timer.cancel();

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const NavigationScreen(),
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFFFFCF5),

      body: SizedBox.expand(
        child: Center(
          child: Column(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              const Text(
                "🌸 Nalam",
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: primaryBlue,
                ),
              ),

              const SizedBox(height: 40),

              Image.asset(
                "assets/icon/nalam_icon.png",
                width: 100,
                height: 100,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: 220,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor:
                      Colors.black12,
                    color: primaryBlue,
                  ),
                )
              ),

              const SizedBox(height: 12),

              Text(
                "${(progress * 100).toInt()}%",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}