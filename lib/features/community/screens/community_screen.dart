import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/community_service.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/user_avatar.dart';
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

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTabIndex;
    CommunityService.instance.ensureCommunitySeeded().catchError((_) {});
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
    final isSignedIn =
        Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

    return StreamBuilder<LeaderboardSnapshot>(
      stream: CommunityService.instance.watchLeaderboard(),
      initialData: isSignedIn ? null : LeaderboardSnapshot.fallback(),
      builder: (context, snapshot) {
        if (isSignedIn &&
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primaryBlue),
          );
        }

        if (isSignedIn && snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    color: Colors.white54,
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Unable to load leaderboard from Firebase.\nPlease deploy updated firestore.rules and check your connection.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      CommunityService.instance
                          .ensureCommunitySeeded()
                          .catchError((_) {});
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final lb = snapshot.data ?? LeaderboardSnapshot.fallback();
        final entries = lb.entries;
        final first = entries.isNotEmpty ? entries[0] : null;
        final second = entries.length > 1 ? entries[1] : null;
        final third = entries.length > 2 ? entries[2] : null;
        final rest = entries.length > 3 ? entries.sublist(3) : const <LeaderboardEntry>[];

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            children: [
              // Score & Current Rank Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your Score: ${lb.currentUserScore}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    lb.currentUserRank,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              if (isSignedIn && lb.needsRulesDeploy)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 14),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Text(
                    'Publish updated firestore.rules in Firebase Console to load all other users.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ),

              if (entries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    'No users ranked yet.\nComplete a workout to appear on the leaderboard!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                )
              else ...[
                // Top 3 Podium (real Firebase users only)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: second != null
                          ? _buildPodiumUser(
                              rank: second.rankLabel,
                              username: second.displayLabel,
                              points: second.pointsLabel,
                              photoUrl: second.photoUrl,
                              isCurrentUser: second.isCurrentUser,
                              avatarSize: 56,
                              ringColor: const Color(0xFFE7B6A8),
                              badgeColor: const Color(0xFFE7B6A8),
                              badgeTextColor: Colors.black87,
                            )
                          : const SizedBox.shrink(),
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
                            rank: first!.rankLabel,
                            username: first.displayLabel,
                            points: first.pointsLabel,
                            photoUrl: first.photoUrl,
                            isCurrentUser: first.isCurrentUser,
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
                      child: third != null
                          ? _buildPodiumUser(
                              rank: third.rankLabel,
                              username: third.displayLabel,
                              points: third.pointsLabel,
                              photoUrl: third.photoUrl,
                              isCurrentUser: third.isCurrentUser,
                              avatarSize: 56,
                              ringColor: const Color(0xFFC8CEB2),
                              badgeColor: const Color(0xFFC8CEB2),
                              badgeTextColor: Colors.black87,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 4th+ Leaderboard List
                ...rest.map((entry) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: entry.isCurrentUser
                          ? const Color(0xFF162230)
                          : const Color(0xFF18181A),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: entry.isCurrentUser
                            ? AppColors.primaryBlue.withValues(alpha: 0.6)
                            : Colors.white.withValues(alpha: 0.04),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 34,
                          child: Text(
                            entry.rankLabel,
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
                            child: UserAvatar(
                              photoUrl: entry.photoUrl,
                              useCurrentUserFallback: entry.isCurrentUser,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.displayLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (entry.completedWorkouts > 0)
                                Text(
                                  '${entry.completedWorkouts} workouts',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 9,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          entry.pointsLabel,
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
            ],
          ),
        );
      },
    );
  }

  Widget _buildPodiumUser({
    required String rank,
    required String username,
    required String points,
    String? photoUrl,
    bool isCurrentUser = false,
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
                child: UserAvatar(
                  photoUrl: photoUrl,
                  useCurrentUserFallback: isCurrentUser,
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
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
          child: StreamBuilder<List<ChallengeItem>>(
            stream: CommunityService.instance.watchChallenges(),
            builder: (context, snapshot) {
              final challenges =
                  snapshot.data ?? CommunityService.defaultChallenges;

              return ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: challenges.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final item = challenges[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ChallengeDetailScreen(
                            title: item.title,
                            challenge: item,
                          ),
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
                            item.imagePath,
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
                                  item.cardTitle,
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
                                  item.duration,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 10,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  item.minutes,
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
