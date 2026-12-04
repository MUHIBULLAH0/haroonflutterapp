import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import 'challenge_detail_screen.dart';

class CommunityScreen extends StatefulWidget {
  final int initialTabIndex; // 0 = Leaderboard, 1 = Challenges

  const CommunityScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  late int _selectedTab;

  final List<Map<String, String>> _leaderboardEntries = const [
    {'rank': '4th', 'username': '@username', 'points': '360 Points'},
    {'rank': '5th', 'username': '@username', 'points': '320 Points'},
    {'rank': '6th', 'username': '@username', 'points': '320 Points'},
    {'rank': '7th', 'username': '@username', 'points': '310 Points'},
  ];

  final List<Map<String, String>> _challenges = const [
    {
      'title': 'Squat 100\na Day',
      'duration': '2 weeks',
      'minutes': '28 Mints',
      'image': 'assets/images/workouts/squat_challenge.jpg',
    },
    {
      'title': 'Squat 100\na Day',
      'duration': '2 weeks',
      'minutes': '28 Mints',
      'image': 'assets/images/workouts/squat_challenge.jpg',
    },
    {
      'title': 'Squat 100\na Day',
      'duration': '2 weeks',
      'minutes': '28 Mints',
      'image': 'assets/images/workouts/squat_challenge.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Community',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Merriweather Sans',
                ),
              ),

              const SizedBox(height: 16),

              // Toggle Pills: Leaderboard / Challenges
              Row(
                children: [
                  Expanded(
                    child: _buildTogglePill(
                      label: 'Leaderboard',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTogglePill(
                      label: _selectedTab == 0 ? 'Challenge' : 'Challenges',
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Active Tab Content
              Expanded(
                child: _selectedTab == 0
                    ? _buildLeaderboardTab()
                    : _buildChallengesTab(),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
    );
  }

  Widget _buildTogglePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : const Color(0xFF1A1A1C),
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // ==========================================
  // TAB 1: LEADERBOARD
  // ==========================================
  Widget _buildLeaderboardTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          // Score & Current Rank Row
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Score: 220',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '27th',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Top 3 Podium
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _buildPodiumUser(
                  rank: '2nd',
                  username: '@Username',
                  points: '390 Points',
                  avatarSize: 56,
                  ringColor: const Color(0xFFE7B6A8),
                  badgeColor: const Color(0xFFE7B6A8),
                  badgeTextColor: Colors.black87,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    SizedBox(
                      width: 48,
                      height: 36,
                      child: CustomPaint(painter: _CrownPainter()),
                    ),
                    const SizedBox(height: 2),
                    _buildPodiumUser(
                      rank: '1st',
                      username: '@alikhan',
                      points: '400 Points',
                      avatarSize: 82,
                      ringColor: AppColors.primaryBlue,
                      badgeColor: AppColors.primaryBlue,
                      badgeTextColor: Colors.white,
                      isFirst: true,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _buildPodiumUser(
                  rank: '3rd',
                  username: '@Username',
                  points: '370 Points',
                  avatarSize: 56,
                  ringColor: const Color(0xFFC8CEB2),
                  badgeColor: const Color(0xFFC8CEB2),
                  badgeTextColor: Colors.black87,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // 4th - 7th Leaderboard List
          ..._leaderboardEntries.map((entry) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF18181A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.04),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: Text(
                      entry['rank']!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ClipOval(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: Image.asset(
                        'assets/images/avatars/profile.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry['username']!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Text(
                    entry['points']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPodiumUser({
    required String rank,
    required String username,
    required String points,
    required double avatarSize,
    required Color ringColor,
    required Color badgeColor,
    required Color badgeTextColor,
    bool isFirst = false,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ringColor, width: isFirst ? 2.5 : 2),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/avatars/profile.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              bottom: -8,
              child: Container(
                width: isFirst ? 28 : 22,
                height: isFirst ? 28 : 22,
                decoration: BoxDecoration(
                  color: badgeColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text(
                  rank,
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: isFirst ? 10 : 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          username,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 9.5,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          points,
          style: TextStyle(
            color: Colors.white,
            fontSize: isFirst ? 12 : 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: CHALLENGES
  // ==========================================
  Widget _buildChallengesTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Challenge',
          style: TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
            fontFamily: 'Merriweather Sans',
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: _challenges.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final item = _challenges[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChallengeDetailScreen(),
                    ),
                  );
                },
                child: Container(
                  height: 155,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        item['image']!,
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              const Color(0xFF1F1F21),
                              const Color(0xFF1F1F21).withValues(alpha: 0.78),
                              Colors.transparent,
                            ],
                            stops: const [0.0, 0.42, 0.85],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Merriweather Sans',
                                height: 1.25,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              item['duration']!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              item['minutes']!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CrownPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.14, h * 0.84)
      ..lineTo(w * 0.08, h * 0.30)
      ..lineTo(w * 0.32, h * 0.56)
      ..lineTo(w * 0.50, h * 0.18)
      ..lineTo(w * 0.68, h * 0.56)
      ..lineTo(w * 0.92, h * 0.30)
      ..lineTo(w * 0.86, h * 0.84)
      ..close();

    canvas.drawPath(path, Paint()..color = const Color(0xFFFFC107));

    // Crown band & jewels
    canvas.drawRect(
      Rect.fromLTWH(w * 0.14, h * 0.72, w * 0.72, h * 0.12),
      Paint()..color = const Color(0xFFFFA000),
    );

    final tipPaint = Paint()..color = const Color(0xFFFFD54F);
    canvas.drawCircle(Offset(w * 0.08, h * 0.26), 3.2, tipPaint);
    canvas.drawCircle(Offset(w * 0.50, h * 0.14), 3.8, tipPaint);
    canvas.drawCircle(Offset(w * 0.92, h * 0.26), 3.2, tipPaint);

    // Center red jewel
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.56),
      3.5,
      Paint()..color = const Color(0xFFE53935),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
