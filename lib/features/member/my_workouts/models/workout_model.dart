import 'package:flutter/material.dart';

class WorkoutExercise {
  final int id;
  final int stepNumber; // e.g. 8 for 08/12
  final int totalSteps; // 12
  final String title;
  final String description;
  final String durationText;
  final int totalDurationSeconds;
  final double progress;
  final String imagePath;
  final String thumbnailPath;
  final Color? bottomCardColor;
  final Color textColor;
  final Color subtitleColor;

  const WorkoutExercise({
    required this.id,
    required this.stepNumber,
    this.totalSteps = 12,
    required this.title,
    required this.description,
    this.durationText = '08 Mints',
    this.totalDurationSeconds = 90,
    this.progress = 0.0,
    required this.imagePath,
    required this.thumbnailPath,
    this.bottomCardColor,
    this.textColor = Colors.white,
    this.subtitleColor = Colors.white70,
  });
}

class WorkoutSessionData {
  static const String sessionTitle = 'Flexibility + Recovery';
  static const String sessionDescription =
      'This session focuses on improving mobility, reducing muscle tension, '
      'and enhancing overall flexibility through controlled stretches and '
      'mindful movements. Perfect for post-workout recovery or rest days, '
      'these exercises help prevent injury, support joint health, and '
      'promote relaxation for both body and mind.';
  static const String sessionDuration = '34 Mins';
  static const String sessionExerciseCount = '12 Exercise';
  static const String bannerImage = 'assets/images/workouts/recovery_banner.png';

  static List<WorkoutExercise> getExercises() {
    return [
      const WorkoutExercise(
        id: 1,
        stepNumber: 1,
        title: 'Tree Pose',
        description: 'Focus on balance, stability, and calming mental focus.',
        durationText: '08 Mints',
        progress: 0.85,
        imagePath: 'assets/images/workouts/tree_pose.png',
        thumbnailPath: 'assets/images/workouts/tree_pose_thumb.png',
      ),
      const WorkoutExercise(
        id: 2,
        stepNumber: 2,
        title: 'Cobra Stretch',
        description: 'Opens chest and strengthens the spine and lower back.',
        durationText: '08 Mints',
        progress: 0.03,
        imagePath: 'assets/images/workouts/cobra_strength.png',
        thumbnailPath: 'assets/images/workouts/cobra_stretch.png',
      ),
      const WorkoutExercise(
        id: 3,
        stepNumber: 3,
        title: 'Bridge Pose',
        description: 'Engages glutes, hamstrings, and stretches hip flexors.',
        durationText: '08 Mints',
        progress: 0.0,
        imagePath: 'assets/images/workouts/workout.png',
        thumbnailPath: 'assets/images/workouts/bridge_pose.png',
      ),
    ];
  }
}
