import 'dart:async';
import 'package:flutter/material.dart';
import '../../../community/screens/community_screen.dart';
import '../models/workout_model.dart';
import '../widgets/exercise_timer_widget.dart';
import '../widgets/workout_completion_dialog.dart';

class ExerciseSessionScreen extends StatefulWidget {
  final int initialExerciseIndex;
  final List<WorkoutExercise>? exercises;
  final String? headerTitle;
  final String? completionTitle;

  const ExerciseSessionScreen({
    super.key,
    this.initialExerciseIndex = 0,
    this.exercises,
    this.headerTitle,
    this.completionTitle,
  });

  @override
  State<ExerciseSessionScreen> createState() => _ExerciseSessionScreenState();
}

class _ExerciseSessionScreenState extends State<ExerciseSessionScreen> {
  late List<WorkoutExercise> exercises;
  late int currentIndex;

  int elapsedSeconds = 24; // starting at 00:24 as depicted in mockup
  late int totalSeconds;
  bool isRunning = true;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    exercises = widget.exercises ?? WorkoutSessionData.getExercises();
    currentIndex = widget.initialExerciseIndex.clamp(0, exercises.length - 1);
    totalSeconds = exercises[currentIndex].totalDurationSeconds;
    _startTimer();
  }

  void _startTimer() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!isRunning) return;

      if (elapsedSeconds < totalSeconds) {
        setState(() {
          elapsedSeconds++;
        });
      } else {
        t.cancel();
        setState(() {
          isRunning = false;
        });
        _onWorkoutFinished();
      }
    });
  }

  void _toggleTimer() {
    setState(() {
      isRunning = !isRunning;
    });
  }

  void _previousExercise() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        elapsedSeconds = 0;
        totalSeconds = exercises[currentIndex].totalDurationSeconds;
      });
    }
  }

  void _nextExercise() {
    if (currentIndex < exercises.length - 1) {
      setState(() {
        currentIndex++;
        elapsedSeconds = 0;
        totalSeconds = exercises[currentIndex].totalDurationSeconds;
      });
    } else {
      // Reached the end of the workout session
      timer?.cancel();
      setState(() {
        isRunning = false;
      });
      _onWorkoutFinished();
    }
  }

  void _onWorkoutFinished() {
    WorkoutCompletionDialog.show(
      context,
      title: widget.completionTitle ??
          "Congratulation You've completing your workout!",
      onBackToWorkout: () {
        Navigator.pop(context); // close dialog
        if (Navigator.canPop(context)) {
          Navigator.pop(context); // return to workout overview
        }
      },
      onSeeLeaderboard: () {
        Navigator.pop(context); // close dialog
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const CommunityScreen()),
          (route) => route.isFirst,
        );
      },
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentExercise = exercises[currentIndex];
    final hasBottomCard = currentExercise.bottomCardColor != null;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Full-screen exercise background image
          Positioned.fill(
            child: Image.asset(
              currentExercise.imagePath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFE8DFD8),
                  child: const Center(
                    child: Icon(
                      Icons.fitness_center,
                      size: 80,
                      color: Colors.black26,
                    ),
                  ),
                );
              },
            ),
          ),

          // 2. Top-left circular Back Button + Step Counter / Day Title
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: Colors.black.withValues(alpha: 0.25),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.headerTitle ??
                      '${currentExercise.stepNumber.toString().padLeft(2, '0')}/${currentExercise.totalSteps.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Merriweather Sans',
                  ),
                ),
              ],
            ),
          ),

          // 3. Side Navigation Buttons (< and >)
          Positioned(
            left: 14,
            top: 0,
            bottom: 80,
            child: Center(
              child: GestureDetector(
                onTap: currentIndex > 0 ? _previousExercise : null,
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: currentIndex > 0
                      ? Colors.black.withValues(alpha: 0.25)
                      : Colors.black.withValues(alpha: 0.12),
                  child: Icon(
                    Icons.chevron_left,
                    color: currentIndex > 0 ? Colors.white : Colors.white54,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            right: 14,
            top: 0,
            bottom: 80,
            child: Center(
              child: GestureDetector(
                onTap: _nextExercise,
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: Colors.black.withValues(alpha: 0.25),
                  child: const Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),

          // 4. Bottom Info Section & Controls
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: hasBottomCard
                ? Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      18,
                      20,
                      MediaQuery.of(context).padding.bottom + 16,
                    ),
                    decoration: BoxDecoration(
                      color: currentExercise.bottomCardColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentExercise.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: currentExercise.textColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Merriweather Sans',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          currentExercise.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: currentExercise.subtitleColor,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ExerciseTimerWidget(
                          currentSeconds: elapsedSeconds,
                          totalSeconds: totalSeconds,
                          isRunning: isRunning,
                          onToggleTimer: _toggleTimer,
                        ),
                      ],
                    ),
                  )
                : Container(
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      MediaQuery.of(context).padding.bottom + 18,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentExercise.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: currentExercise.textColor,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Merriweather Sans',
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          currentExercise.description,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: currentExercise.subtitleColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ExerciseTimerWidget(
                          currentSeconds: elapsedSeconds,
                          totalSeconds: totalSeconds,
                          isRunning: isRunning,
                          onToggleTimer: _toggleTimer,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
