import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/community_service.dart';
import '../../member/my_workouts/screens/exercise_session_screen.dart';

class ChallengeDetailScreen extends StatelessWidget {
  final String title;
  final ChallengeItem? challenge;

  const ChallengeDetailScreen({
    super.key,
    this.title = 'Squat 100 a Day',
    this.challenge,
  });

  @override
  Widget build(BuildContext context) {
    final activeChallenge =
        challenge ?? CommunityService.defaultChallenges.first;
    final displayTitle =
        challenge != null ? activeChallenge.title : title;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Hero Image + Back Button
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 235,
                  child: Image.asset(
                    'assets/images/workouts/squat_challenge.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(color: AppColors.cardColor);
                    },
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.9),
                        ],
                        stops: const [0.0, 0.72, 1.0],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 16,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.black.withValues(alpha: 0.35),
                      child: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Challenge Overview Details + Durations List
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Merriweather Sans',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      activeChallenge.description,
                      style: const TextStyle(
                        color: Color(0xFFB5B5B5),
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 3 Metadata Chips
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildInfoChip(
                            Icons.timer_outlined, activeChallenge.minutes),
                        _buildInfoChip(
                            Icons.hourglass_bottom, activeChallenge.duration),
                        _buildInfoChip(
                          Icons.emoji_events_outlined,
                          activeChallenge.totalPointsText,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Durations',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Merriweather Sans',
                      ),
                    ),
                    const SizedBox(height: 12),

                    StreamBuilder<Map<String, double>>(
                      stream: CommunityService.instance
                          .watchChallengeProgress(activeChallenge.id),
                      builder: (context, snapshot) {
                        final progressMap = snapshot.data ?? const {};

                        return Column(
                          children: activeChallenge.days.map((day) {
                            final dayTitle = day.title;
                            final duration = day.duration;
                            final progress =
                                progressMap['${day.dayNumber}'] ??
                                    day.defaultProgress;

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ExerciseSessionScreen(
                                      exercises: activeChallenge.exercises,
                                      headerTitle: dayTitle,
                                      challengeId: activeChallenge.id,
                                      challengeTitle: displayTitle,
                                      challengeDayNumber: day.dayNumber,
                                      pointsEarned: activeChallenge.pointsPerDay,
                                      completionTitle:
                                          "Congratulation You've earned ${activeChallenge.pointsPerDay} points for completing your workout!",
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1C),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.05),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: SizedBox(
                                        width: 44,
                                        height: 44,
                                        child: Image.asset(
                                          activeChallenge.imagePath,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            dayTitle,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            duration,
                                            style: const TextStyle(
                                              color: Color(0xFF9E9E9E),
                                              fontSize: 10,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                            child: LinearProgressIndicator(
                                              value: progress,
                                              minHeight: 3,
                                              backgroundColor: Colors.white
                                                  .withValues(alpha: 0.12),
                                              valueColor:
                                                  const AlwaysStoppedAnimation<
                                                      Color>(
                                                AppColors.primaryBlue,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Icon(
                                      Icons.chevron_right,
                                      color: Colors.white70,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
