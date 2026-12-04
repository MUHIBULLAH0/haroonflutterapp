import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import 'payment_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selectedPlanIndex = 1; // Monthly selected by default

  final List<Map<String, String>> _features = const [
    {
      'title': 'Custom Workout Plans',
      'desc': 'Tailored to your goals and fitness level',
    },
    {
      'title': 'Progress Analytics',
      'desc': 'Advanced charts and insights',
    },
    {
      'title': 'Unlimited Access',
      'desc': 'All workouts, challenges, and tracking tools',
    },
    {
      'title': 'Exclusive Challenges',
      'desc': 'Exclusive Challenges',
    },
    {
      'title': 'Priority Support',
      'desc': 'Fast responses & Pro-only tips',
    },
  ];

  final List<Map<String, String?>> _plans = const [
    {
      'name': 'Weekly',
      'price': '\$7.99',
      'daily': 'only \$1.14/day',
      'badge': null,
    },
    {
      'name': 'Monthly',
      'price': '\$14.99',
      'daily': 'only \$0.49/day',
      'badge': 'Most Popular',
    },
    {
      'name': 'Yearly',
      'price': '\$69.99',
      'daily': 'only \$0.19/day',
      'badge': 'Best Value',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1C1C1E),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Subscription',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Merriweather Sans',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 26),

              // Hero Title & Subtitle
              const Text(
                'Get PureMove Pro',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Merriweather Sans',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Unlock your full potential with PureMove Pro —\n'
                'advanced tracking, exclusive workouts, and more!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 10.5,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 28),

              // Feature List
              Column(
                children: _features.map((feature) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.chevron_right,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 11,
                                height: 1.35,
                              ),
                              children: [
                                TextSpan(
                                  text: '${feature['title']} ',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: '– ${feature['desc']}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),

              const Spacer(),

              // Pricing Plans Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(_plans.length, (index) {
                  final plan = _plans[index];
                  final isSelected = _selectedPlanIndex == index;
                  final isCenter = index == 1;
                  final badge = plan['badge'];

                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: index == 1 ? 8 : 0,
                      ),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPlanIndex = index;
                          });
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            Container(
                              width: double.infinity,
                              height: isCenter ? 130 : 108,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF161B22)
                                    : const Color(0xFF18181A),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryBlue
                                      : Colors.white.withValues(alpha: 0.06),
                                  width: isSelected ? 1.4 : 1,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (badge != null) const SizedBox(height: 6),
                                  Text(
                                    plan['name']!,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    plan['price']!,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isCenter ? 18 : 16,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Merriweather Sans',
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    plan['daily']!,
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 8.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (badge != null)
                              Positioned(
                                top: -10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 3.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlue,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    badge,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 28),

              // Cancel Anytime
              const Text(
                'Cancel Anytime',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 12),

              // Subscribe Now CTA Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () async {
                    final plan = _plans[_selectedPlanIndex];
                    final subscribed = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentScreen(
                          planName: plan['name']!,
                          priceText: plan['price']!,
                        ),
                      ),
                    );
                    if (!context.mounted) return;
                    if (subscribed != null) {
                      Navigator.pop(context, subscribed);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    'Subscribe Now',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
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
