import 'package:flutter/material.dart';
import 'package:gym_app/features/onboarding/presentation/screens/onboardscreeen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          'LOGO',
          style: const TextStyle(
            fontFamily: 'Merriweather Sans',
            fontSize: 56,
            fontWeight: FontWeight.bold,
            color: Color(0xff1E90FF),
          ),
        ),
      ),
    );
  }
}

