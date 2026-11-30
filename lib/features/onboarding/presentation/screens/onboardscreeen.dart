import 'package:flutter/material.dart';
import 'package:gym_app/features/auth/login/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int currentPage = 0;

  final List<Map<String, String>> onboardingData = [
    {
      'image': 'assets/images/onboarding/onboard1.png',
      'title': 'Welcome to PureMove Fitness App',
      'description':
          'Discover a personalized path to a healthier, stronger you — anytime, anywhere.',
    },
    {
      'image': 'assets/images/onboarding/onboard2.png',
      'title': 'Build Your Fitness Routine',
      'description':
          'Explore workouts designed to match your goals and fitness level.',
    },
    {
      'image': 'assets/images/onboarding/onboard3.png',
      'title': 'Achieve Your Goals',
      'description':
          'Track your progress, stay motivated, and become a stronger version of yourself.',
    },
  ];

  void nextPage() {
    if (currentPage < onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final imageHeight = constraints.maxHeight * 0.52 > 460
                ? 460.0
                : constraints.maxHeight * 0.52;

            return Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingData.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final page = onboardingData[index];

                      return Column(
                        children: [
                          Image.asset(
                            page['image']!,
                            width: 343,
                            height: imageHeight,
                            fit: BoxFit.cover,
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: 313,
                            height: 80,
                            child: Text(
                              page['title']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Merriweather Sans',
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: 313,
                            height: 60,
                            child: Text(
                              page['description']!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                fontFamily: 'Merriweather Sans',
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(onboardingData.length, (index) {
                          final isActive = currentPage == index;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 6),
                            width: isActive ? 36 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xff1E88E5)
                                  : Colors.grey[700],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      TextButton(
                        onPressed: nextPage,
                        child: Text(
                          currentPage == onboardingData.length - 1
                              ? 'Get Started'
                              : 'Next',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
