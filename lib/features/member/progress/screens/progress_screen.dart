import 'package:flutter/material.dart';
import '../../../../core/services/progress_service.dart';

class ProgressScreen extends StatefulWidget {
  final String title;

  const ProgressScreen({
    super.key,
    this.title = 'Progress',
  });

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  // Theme colors matching the app
  static const Color backgroundColor = Color(0xFF111111);
  static const Color cardColor = Color(0xFF1D1D1D);
  static const Color blueColor = Color(0xFF2196F3);

  int _selectedStatIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: StreamBuilder<ProgressSummaryData>(
          stream: ProgressService.instance.watchProgressSummary(),
          builder: (context, snapshot) {
            final summary = snapshot.data ?? ProgressSummaryData.fallback();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // 1. Header with Back Button and Title
                  buildHeader(context),

                  const SizedBox(height: 20),

                  // 2. Top Statistics Section (Completed Workouts, Steps, Calories)
                  buildStatisticsRow(summary),

                  const SizedBox(height: 20),

                  // 3. Progress Chart Card
                  buildProgressChartCard(summary),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // Top header with circular dark back button and screen title
  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Color(0xFF1C1C1E),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.chevron_left,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Merriweather Sans',
          ),
        ),
      ],
    );
  }

  // Top Statistics Row
  Widget buildStatisticsRow(ProgressSummaryData summary) {
    return SizedBox(
      height: 135,
      child: Row(
        children: [
          // Left card: Completed workouts
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedStatIndex = 0;
                });
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(22),
                  border: _selectedStatIndex == 0
                      ? Border.all(color: blueColor, width: 2)
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.fitness_center,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${summary.completedWorkouts}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Completed\nworkouts',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Right column: Steps and Calories
          Expanded(
            child: Column(
              children: [
                // Steps Card
                Expanded(
                  child: buildSmallStatCard(
                    icon: Icons.directions_walk,
                    value: summary.formattedSteps,
                    label: 'Steps',
                    showBorder: _selectedStatIndex == 1,
                    onTap: () {
                      setState(() {
                        _selectedStatIndex = 1;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 10),
                // Calories Card
                Expanded(
                  child: buildSmallStatCard(
                    icon: Icons.local_fire_department,
                    value: summary.formattedCalories,
                    label: 'Calories',
                    showBorder: _selectedStatIndex == 2,
                    onTap: () {
                      setState(() {
                        _selectedStatIndex = 2;
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget for small stat cards (Steps, Calories)
  Widget buildSmallStatCard({
    required IconData icon,
    required String value,
    required String label,
    bool showBorder = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: showBorder ? Border.all(color: blueColor, width: 2) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Bottom Progress Chart Card
  Widget buildProgressChartCard(ProgressSummaryData summary) {
    final days = summary.weeklyPoints.map((p) => p.chartLabel).toList();
    final ratios = summary.weeklyPoints.map((p) => p.ratio).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Progress and percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progress',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${summary.progressPercent}%',
                style: const TextStyle(
                  color: blueColor,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Chart with Y-axis percentages on the left
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Y-axis percentage labels
              const Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('80%', style: TextStyle(color: Colors.white54, fontSize: 8)),
                  SizedBox(height: 16),
                  Text('60%', style: TextStyle(color: Colors.white54, fontSize: 8)),
                  SizedBox(height: 16),
                  Text('40%', style: TextStyle(color: Colors.white54, fontSize: 8)),
                  SizedBox(height: 16),
                  Text('20%', style: TextStyle(color: Colors.white54, fontSize: 8)),
                  SizedBox(height: 16),
                  Text('00%', style: TextStyle(color: Colors.white54, fontSize: 8)),
                ],
              ),

              const SizedBox(width: 8),

              // The wavy line graph
              Expanded(
                child: SizedBox(
                  height: 130,
                  child: CustomPaint(
                    painter: SimpleWaveChartPainter(
                      lineColor: blueColor,
                      ratios: ratios,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // X-axis Day labels at the bottom
          Padding(
            padding: const EdgeInsets.only(left: 28.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: days.map((day) {
                return Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 8,
                    height: 1.3,
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// Simple and clean custom painter to draw the wavy progress curve
class SimpleWaveChartPainter extends CustomPainter {
  final Color lineColor;
  final List<double> ratios;

  SimpleWaveChartPainter({
    required this.lineColor,
    required this.ratios,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Define line paint
    final Paint linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // 2. Define gradient fill under the line
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.35),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // 3. Smooth multi-peak cubic wave curve from 7-day progress ratios
    final safeRatios = ratios.isNotEmpty
        ? ratios
        : const [0.15, 0.70, 0.25, 0.62, 0.30, 0.78, 0.88];
    final count = safeRatios.length;
    final points = List.generate(count, (i) {
      final x = count == 1 ? size.width / 2 : (size.width * i) / (count - 1);
      final y = size.height * (1.0 - safeRatios[i].clamp(0.05, 0.96));
      return Offset(x, y);
    });

    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final current = points[i];
      final next = points[i + 1];
      final controlX = (current.dx + next.dx) / 2;
      path.cubicTo(
        controlX,
        current.dy,
        controlX,
        next.dy,
        next.dx,
        next.dy,
      );
    }

    // 4. Create closed path for the fill shader
    final Path fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // Draw the gradient fill, then the line on top
    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant SimpleWaveChartPainter oldDelegate) =>
      oldDelegate.ratios != ratios || oldDelegate.lineColor != lineColor;
}
