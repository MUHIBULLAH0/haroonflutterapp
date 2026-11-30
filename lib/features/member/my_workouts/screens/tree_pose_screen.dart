import 'package:flutter/material.dart';
import 'exercise_session_screen.dart';

class TreePoseScreen extends StatelessWidget {
  final String exerciseName;
  final String imagePath;

  const TreePoseScreen({
    super.key,
    required this.exerciseName,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    // Forwards directly to the enhanced interactive ExerciseSessionScreen
    return const ExerciseSessionScreen(
      initialExerciseIndex: 7, // 08/12 Child's Pose
    );
  }
}
