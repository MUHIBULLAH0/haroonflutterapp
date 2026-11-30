import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class WorkoutCompletionDialog extends StatelessWidget {
  final VoidCallback onBackToWorkout;
  final VoidCallback onSeeLeaderboard;

  const WorkoutCompletionDialog({
    super.key,
    required this.onBackToWorkout,
    required this.onSeeLeaderboard,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onBackToWorkout,
    required VoidCallback onSeeLeaderboard,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (context) => WorkoutCompletionDialog(
        onBackToWorkout: onBackToWorkout,
        onSeeLeaderboard: onSeeLeaderboard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.84,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          decoration: BoxDecoration(
            color: const Color(0xFF191919),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Celebration Icon / Confetti Graphic
              _buildCelebrationGraphic(),

              const SizedBox(height: 18),

              // Title
              const Text(
                "Congratulation You've completing your workout!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.2,
                ),
              ),

              const SizedBox(height: 12),

              // Subtitle
              const Text(
                "You're making serious progress — keep going and see how you stack up on the leaderboard!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFB0B0B0),
                  fontSize: 11,
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons Row
              Row(
                children: [
                  // Back to Workout
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onBackToWorkout,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(
                          color: AppColors.primaryBlue.withValues(alpha: 0.7),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        backgroundColor: Colors.transparent,
                      ),
                      child: const Text(
                        'Back to Workout',
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // See Leaderboard
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onSeeLeaderboard,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppColors.primaryBlue,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'See Leaderboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCelebrationGraphic() {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background soft glow
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
            ),
          ),
          // Confetti dots & sparkles
          Positioned(
            top: 6,
            left: 14,
            child: _confettiStar(const Color(0xFFFFC107), 8),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: _confettiDot(const Color(0xFF4CAF50), 6),
          ),
          Positioned(
            top: 2,
            right: 26,
            child: _confettiStar(const Color(0xFFFF5722), 7),
          ),
          Positioned(
            bottom: 12,
            left: 10,
            child: _confettiDot(const Color(0xFF2196F3), 5),
          ),
          Positioned(
            bottom: 10,
            right: 14,
            child: _confettiStar(const Color(0xFFFFEB3B), 7),
          ),
          // Center Party Popper Icon
          Transform.rotate(
            angle: -0.2,
            child: const Icon(
              Icons.celebration,
              color: Color(0xFF4FC3F7),
              size: 44,
            ),
          ),
        ],
      ),
    );
  }

  Widget _confettiStar(Color color, double size) {
    return Icon(Icons.star, color: color, size: size);
  }

  Widget _confettiDot(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
