import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../models/workout_model.dart';
import '../widgets/workout_item_card.dart';
import 'exercise_session_screen.dart';

class WorkoutOverviewScreen extends StatelessWidget {
  const WorkoutOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final exercises = WorkoutSessionData.getExercises();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Top Hero Image with Back Button
            Stack(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 220,
                  child: Image.asset(
                    WorkoutSessionData.bannerImage,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFF3C8C4),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.self_improvement,
                          size: 64,
                          color: Colors.white70,
                        ),
                      );
                    },
                  ),
                ),

                // Subtle gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.4),
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.8),
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),
                ),

                // Back button
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 16,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.black.withValues(alpha: 0.35),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 14,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),
              ],
            ),

            // Workout Details & Exercise List
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Workout Session Title
                    const Text(
                      WorkoutSessionData.sessionTitle,
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Merriweather Sans',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Session Description
                    const Text(
                      WorkoutSessionData.sessionDescription,
                      style: TextStyle(
                        color: Color(0xFFB5B5B5),
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Chips Row: Duration and Exercise count
                    Row(
                      children: [
                        _buildInfoChip(
                          Icons.timer_outlined,
                          WorkoutSessionData.sessionDuration,
                        ),
                        const SizedBox(width: 10),
                        _buildInfoChip(
                          Icons.fitness_center,
                          WorkoutSessionData.sessionExerciseCount,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Workouts Section Title
                    const Text(
                      'Workouts',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Merriweather Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Exercises list
                    ...exercises.map((exercise) {
                      return WorkoutItemCard(
                        exercise: exercise,
                        onTap: () {
                          final initialIndex = exercises.indexOf(exercise);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ExerciseSessionScreen(
                                initialExerciseIndex: initialIndex,
                              ),
                            ),
                          );
                        },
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

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
