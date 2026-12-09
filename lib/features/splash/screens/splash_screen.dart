import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gym_app/features/member/homescreen.dart';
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

    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      final isLoggedIn =
          Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) =>
              isLoggedIn ? const HomeScreen() : const OnboardingScreen(),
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
        child: ClipOval(
          child: SizedBox(
            width: 220,
            height: 220,
            child: Image.asset(
              'assets/images/logo/app_logo.jpg',
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

