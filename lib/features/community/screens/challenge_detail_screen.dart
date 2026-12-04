import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../member/my_workouts/models/workout_model.dart';
import '../../member/my_workouts/screens/exercise_session_screen.dart';

class ChallengeDetailScreen extends StatelessWidget {
  final String title;

  const ChallengeDetailScreen({
    super.key,
    this.title = 'Squat 100 a Day',
  });

  @override
  Widget build(BuildContext context) {
    final days = const [
      {'title': 'Day 01', 'duration': '28 Mints', 'progress': 1.0},
      {'title': 'Day 02', 'duration': '28 Mints', 'progress': 1.0},
      {'title': 'Day 03', 'duration': '28 Mints', 'progress': 0.06},
    ];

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
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Merriweather Sans',
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Take on the Squat 100 challenge and boost your lower body '
                      'power. Commit to 100 squats every day for 2 weeks to build '
                      'strength, improve endurance, and feel the burn!',
                      style: TextStyle(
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
                        _buildInfoChip(Icons.timer_outlined, '34 Mints'),
                        _buildInfoChip(Icons.hourglass_bottom, '02 weeks'),
                        _buildInfoChip(
                          Icons.emoji_events_outlined,
                          '400 Points',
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

                    ...days.map((day) {
                      final dayTitle = day['title'] as String;
                      final duration = day['duration'] as String;
                      final progress = day['progress'] as double;

                      return GestureDetector(
                        onTap: () {
                          const challengeExercises = [
                            WorkoutExercise(
                              id: 1,
                              stepNumber: 1,
                              title: 'Global Squat',
                              description:
                                  'Builds leg and core strength with a held weight',
                              imagePath:
                                  'assets/images/workouts/squat_challenge.jpg',
                              thumbnailPath:
                                  'assets/images/workouts/squat_challenge.jpg',
                              textColor: Colors.black,
                              subtitleColor: Color(0xFF1A1A1A),
                            ),
                            WorkoutExercise(
                              id: 2,
                              stepNumber: 2,
                              title: 'Pulse Squat',
                              description:
                                  'Keeps tension in quads and glutes for deeper endurance',
                              imagePath:
                                  'assets/images/workouts/squat_challenge.jpg',
                              thumbnailPath:
                                  'assets/images/workouts/squat_challenge.jpg',
                              textColor: Colors.black,
                              subtitleColor: Color(0xFF1A1A1A),
                            ),
                            WorkoutExercise(
                              id: 3,
                              stepNumber: 3,
                              title: 'Jump Squat',
                              description:
                                  'Builds explosive lower-body power and stamina',
                              imagePath:
                                  'assets/images/workouts/squat_challenge.jpg',
                              thumbnailPath:
                                  'assets/images/workouts/squat_challenge.jpg',
                              textColor: Colors.black,
                              subtitleColor: Color(0xFF1A1A1A),
                            ),
                          ];

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ExerciseSessionScreen(
                                exercises: challengeExercises,
                                headerTitle: dayTitle,
                                completionTitle:
                                    "Congratulation You've earned 40 points for completing your workout!",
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
                                    'assets/images/workouts/squat_challenge.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        minHeight: 3,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.12),
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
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
                    }),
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
