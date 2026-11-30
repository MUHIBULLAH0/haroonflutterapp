import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ExerciseTimerWidget extends StatelessWidget {
  final int currentSeconds;
  final int totalSeconds;
  final bool isRunning;
  final VoidCallback onToggleTimer;

  const ExerciseTimerWidget({
    super.key,
    required this.currentSeconds,
    required this.totalSeconds,
    required this.isRunning,
    required this.onToggleTimer,
  });

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remaining.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final timeDisplay =
        '${_formatTime(currentSeconds)} / ${_formatTime(totalSeconds)}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Time display capsule
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            timeDisplay,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),

        const SizedBox(width: 10),

        // Play / Pause circular button
        GestureDetector(
          onTap: onToggleTimer,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              isRunning ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}
