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
  static const String sessionDuration = '34 Mints';
  static const String sessionExerciseCount = '12 Exercise';
  static const String bannerImage = 'assets/images/workouts/recovery_banner.png';

  static List<WorkoutExercise> getExercises() {
    return [
      const WorkoutExercise(
        id: 1,
        stepNumber: 8,
        title: 'Tree Pose',
        description: 'Focus on balance, stability, and calming mental focus.',
        durationText: '08 Mints',
        progress: 0.85,
        imagePath: 'assets/images/workouts/tree_pose.png',
        thumbnailPath: 'assets/images/workouts/tree_pose_thumb.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF333333),
      ),
      const WorkoutExercise(
        id: 2,
        stepNumber: 12,
        title: 'Cobra Stretch',
        description: 'Opens chest and strengthens the spine and lower back.',
        durationText: '08 Mints',
        progress: 0.04,
        imagePath: 'assets/images/workouts/cobra_strength.png',
        thumbnailPath: 'assets/images/workouts/cobra_stretch.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF333333),
      ),
      const WorkoutExercise(
        id: 3,
        stepNumber: 3,
        title: 'Bridge Pose',
        description: 'Engages glutes, hamstrings, and stretches hip flexors.',
        durationText: '08 Mints',
        progress: 0.0,
        imagePath: 'assets/images/workouts/recovery_banner.png',
        thumbnailPath: 'assets/images/workouts/bridge_pose.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF333333),
      ),
      const WorkoutExercise(
        id: 4,
        stepNumber: 8,
        title: "Child's Pose",
        description: 'Gently stretches your back, hips, thighs, and ankles.',
        durationText: '08 Mints',
        progress: 0.0,
        imagePath: 'assets/images/workouts/tree_pose.png',
        thumbnailPath: 'assets/images/workouts/tree_pose_thumb.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF333333),
      ),
    ];
  }

  static const String strengthTitle = 'Lower Body Workout';
  static const String strengthDescription =
      'This workout focuses on strengthening your glutes, quads, hamstrings, '
      'and calves through a variety of compound and isolation movements. '
      'Improve lower body strength, balance, and stability while boosting '
      'overall athletic performance and endurance.';
  static const String strengthBannerImage =
      'assets/images/workouts/strength_squat.png';

  static List<WorkoutExercise> getStrengthExercises() {
    return const [
      WorkoutExercise(
        id: 1,
        stepNumber: 1,
        title: 'Lunges',
        description: 'Builds single-leg strength, balance, and glute power.',
        durationText: '08 Mints',
        progress: 0.85,
        imagePath: 'assets/images/workouts/cobra_strength.png',
        thumbnailPath: 'assets/images/workouts/strength_cable.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF1A1A1A),
      ),
      WorkoutExercise(
        id: 2,
        stepNumber: 2,
        title: 'Goblet Squat',
        description: 'Targets quads, core, and hip mobility with control.',
        durationText: '08 Mints',
        progress: 0.85,
        imagePath: 'assets/images/workouts/cobra_strength.png',
        thumbnailPath: 'assets/images/workouts/strength_squat.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF1A1A1A),
      ),
      WorkoutExercise(
        id: 3,
        stepNumber: 3,
        title: 'Deadlifts',
        description: 'Strengthens hamstrings, glutes, and posterior chain.',
        durationText: '08 Mints',
        progress: 0.04,
        imagePath: 'assets/images/workouts/cobra_strength.png',
        thumbnailPath: 'assets/images/workouts/strength_crossover.png',
        textColor: Colors.black,
        subtitleColor: Color(0xFF1A1A1A),
      ),
    ];
  }
}
