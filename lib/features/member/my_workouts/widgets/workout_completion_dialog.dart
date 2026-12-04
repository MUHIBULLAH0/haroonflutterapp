import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class WorkoutCompletionDialog extends StatelessWidget {
  final VoidCallback onBackToWorkout;
  final VoidCallback onSeeLeaderboard;
  final String title;

  const WorkoutCompletionDialog({
    super.key,
    required this.onBackToWorkout,
    required this.onSeeLeaderboard,
    this.title = "Congratulation You've completing your workout!",
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onBackToWorkout,
    required VoidCallback onSeeLeaderboard,
    String title = "Congratulation You've completing your workout!",
  }) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.75),
      builder: (context) => WorkoutCompletionDialog(
        onBackToWorkout: onBackToWorkout,
        onSeeLeaderboard: onSeeLeaderboard,
        title: title,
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
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 12,
                        ),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 12,
                        ),
                        backgroundColor: AppColors.primaryBlue,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text(
                        'See Leaderboard',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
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
      width: 96,
      height: 96,
      child: CustomPaint(painter: _PartyPopperPainter()),
    );
  }
}

class _PartyPopperPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Cone vertices (pointing bottom-left, opening top-right)
    final tip = Offset(w * 0.22, h * 0.84);
    final openTopLeft = Offset(w * 0.30, h * 0.42);
    final openBottomRight = Offset(w * 0.66, h * 0.72);

    // Draw striped cone clipped to triangle
    final conePath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(openTopLeft.dx, openTopLeft.dy)
      ..lineTo(openBottomRight.dx, openBottomRight.dy)
      ..close();

    canvas.save();
    canvas.clipPath(conePath);

    // Base blue fill
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF1E96FC),
    );

    // Orange diagonal stripes matching the Figma popper cone
    final stripePaint = Paint()..color = const Color(0xFFFF6D2E);
    final stripeOffsets = [0.22, 0.44, 0.66];
    for (final t in stripeOffsets) {
      final p1 = Offset.lerp(tip, openTopLeft, t)!;
      final p2 = Offset.lerp(tip, openTopLeft, t + 0.11)!;
      final q2 = Offset.lerp(tip, openBottomRight, t + 0.11)!;
      final q1 = Offset.lerp(tip, openBottomRight, t)!;
      final stripe = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(q2.dx, q2.dy)
        ..lineTo(q1.dx, q1.dy)
        ..close();
      canvas.drawPath(stripe, stripePaint);
    }
    canvas.restore();

    // Dark mouth ellipse at opening of cone
    final mouthCenter = Offset(
      (openTopLeft.dx + openBottomRight.dx) / 2,
      (openTopLeft.dy + openBottomRight.dy) / 2,
    );
    canvas.save();
    canvas.translate(mouthCenter.dx, mouthCenter.dy);
    canvas.rotate(0.70);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w * 0.47, height: h * 0.11),
      Paint()..color = const Color(0xFF103E78),
    );
    canvas.restore();

    // Bursting confetti streamers
    final streamerColors = [
      const Color(0xFFFFB703),
      const Color(0xFFFF595E),
      const Color(0xFF1E96FC),
    ];

    final yellowRibbon = Paint()
      ..color = streamerColors[0]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.47, h * 0.48)
        ..quadraticBezierTo(w * 0.42, h * 0.25, w * 0.56, h * 0.14),
      yellowRibbon,
    );

    final redRibbon = Paint()
      ..color = streamerColors[1]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.55, h * 0.52)
        ..quadraticBezierTo(w * 0.72, h * 0.42, w * 0.84, h * 0.28),
      redRibbon,
    );

    final blueRibbon = Paint()
      ..color = streamerColors[2]
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.62, h * 0.58)
        ..quadraticBezierTo(w * 0.78, h * 0.56, w * 0.87, h * 0.46),
      blueRibbon,
    );

    // 4-point golden stars
    _drawStar(canvas, Offset(w * 0.34, h * 0.22), 7.5, const Color(0xFFFFB703));
    _drawStar(canvas, Offset(w * 0.76, h * 0.18), 6.5, const Color(0xFFFFB703));
    _drawStar(canvas, Offset(w * 0.78, h * 0.58), 6.0, const Color(0xFFFFB703));

    // Small colorful confetti dots
    canvas.drawCircle(
      Offset(w * 0.48, h * 0.12),
      2.6,
      Paint()..color = const Color(0xFFFF595E),
    );
    canvas.drawCircle(
      Offset(w * 0.63, h * 0.24),
      2.4,
      Paint()..color = const Color(0xFF4CC9F0),
    );
    canvas.drawCircle(
      Offset(w * 0.26, h * 0.34),
      2.4,
      Paint()..color = const Color(0xFFFF595E),
    );
    canvas.drawCircle(
      Offset(w * 0.86, h * 0.38),
      2.3,
      Paint()..color = const Color(0xFFFFB703),
    );
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final r = i.isEven ? radius : radius * 0.38;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
