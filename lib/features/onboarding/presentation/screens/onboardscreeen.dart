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
      'title': 'Welcome to PureMove\nFitness app',
      'description':
          'Discover a personalized path to a healthier, stronger you — anytime, anywhere.',
    },
    {
      'image': 'assets/images/onboarding/onboard2.png',
      'title': 'Set Your Fitness Goals',
      'description':
          "Choose what you want to achieve — whether it's weight loss, muscle gain, or building endurance.",
    },
    {
      'image': 'assets/images/onboarding/onboard3.png',
      'title': 'Connect for Smarter\nTracking',
      'description':
          'Sync with your health data to get tailored workouts and progress insights.',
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
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxImageWidth = constraints.maxWidth - 32;
            final rawHeight = constraints.maxHeight * 0.56 > 451
                ? 451.0
                : constraints.maxHeight * 0.56;
            const imageAspectRatio = 1372 / 1804;
            final imageWidth = (rawHeight * imageAspectRatio) > maxImageWidth
                ? maxImageWidth
                : rawHeight * imageAspectRatio;
            final imageHeight = imageWidth / imageAspectRatio;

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

                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: SizedBox(
                                width: imageWidth,
                                height: imageHeight,
                                child: Image.asset(
                                  page['image']!,
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              page['title']!,
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Merriweather Sans',
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              page['description']!,
                              textAlign: TextAlign.left,
                              style: const TextStyle(
                                color: Color(0xFFB5B5B5),
                                fontSize: 12.5,
                                fontWeight: FontWeight.normal,
                                fontFamily: 'Merriweather Sans',
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: List.generate(onboardingData.length, (index) {
                          final isActive = currentPage == index;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.only(right: 6),
                            width: isActive ? 28 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? const Color(0xFF2196F3)
                                  : const Color(0xFF555555),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),

                      ElevatedButton(
                        onPressed: nextPage,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2196F3),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 13,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          currentPage == onboardingData.length - 1
                              ? 'Get Started'
                              : 'Next',
                          style: const TextStyle(
                            fontSize: 13,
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
