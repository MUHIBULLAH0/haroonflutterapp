import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/workout_service.dart';
import '../models/workout_model.dart';
import '../widgets/workout_item_card.dart';
import 'exercise_session_screen.dart';

class WorkoutOverviewScreen extends StatelessWidget {
  final String? workoutId;
  final String title;
  final String description;
  final String bannerImage;
  final String duration;
  final String exerciseCount;
  final String sectionTitle;
  final List<WorkoutExercise>? exercises;

  const WorkoutOverviewScreen({
    super.key,
    this.workoutId,
    this.title = WorkoutSessionData.sessionTitle,
    this.description = WorkoutSessionData.sessionDescription,
    this.bannerImage = WorkoutSessionData.bannerImage,
    this.duration = WorkoutSessionData.sessionDuration,
    this.exerciseCount = WorkoutSessionData.sessionExerciseCount,
    this.sectionTitle = 'Workouts',
    this.exercises,
  });

  @override
  Widget build(BuildContext context) {
    final exerciseList = exercises ?? WorkoutSessionData.getExercises();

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
                    bannerImage,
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

                // Subtle bottom blend into dark background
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

                // Back button
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 16,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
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
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Merriweather Sans',
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Session Description
                    Text(
                      description,
                      style: const TextStyle(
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
                          duration,
                        ),
                        const SizedBox(width: 10),
                        _buildInfoChip(
                          Icons.fitness_center,
                          exerciseCount,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Workouts Section Title
                    Text(
                      sectionTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'Merriweather Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Exercises list (with live Firestore user progress)
                    StreamBuilder<Map<String, double>>(
                      stream: WorkoutService.instance
                          .watchWorkoutProgress(workoutId ?? ''),
                      builder: (context, snapshot) {
                        final progressMap = snapshot.data ?? const {};
                        final mergedExercises = exerciseList.map((ex) {
                          final savedProgress = progressMap['${ex.id}'];
                          if (savedProgress == null) return ex;
                          return WorkoutExercise(
                            id: ex.id,
                            stepNumber: ex.stepNumber,
                            totalSteps: ex.totalSteps,
                            title: ex.title,
                            description: ex.description,
                            durationText: ex.durationText,
                            totalDurationSeconds: ex.totalDurationSeconds,
                            progress: savedProgress,
                            imagePath: ex.imagePath,
                            thumbnailPath: ex.thumbnailPath,
                            bottomCardColor: ex.bottomCardColor,
                            textColor: ex.textColor,
                            subtitleColor: ex.subtitleColor,
                          );
                        }).toList();

                        return Column(
                          children: mergedExercises.map((exercise) {
                            return WorkoutItemCard(
                              exercise: exercise,
                              onTap: () {
                                final initialIndex =
                                    mergedExercises.indexOf(exercise);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ExerciseSessionScreen(
                                      initialExerciseIndex: initialIndex,
                                      exercises: mergedExercises,
                                      workoutId: workoutId,
                                      workoutTitle: title,
                                    ),
                                  ),
                                );
                              },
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
