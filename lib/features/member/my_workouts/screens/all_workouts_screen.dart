import 'package:flutter/material.dart';
import '../../../../core/services/workout_service.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import 'workout_overview_screen.dart';

class AllWorkoutsScreen extends StatefulWidget {
  final bool showBottomNav;

  const AllWorkoutsScreen({
    super.key,
    this.showBottomNav = false,
  });

  @override
  State<AllWorkoutsScreen> createState() => _AllWorkoutsScreenState();
}

class _AllWorkoutsScreenState extends State<AllWorkoutsScreen> {
  // Theme Colors
  static const Color backgroundColor = Color(0xFF111111);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color blueColor = Color(0xFF2196F3);
  static const Color inactiveTextColor = Color(0xFF388BFD);

  // Selected Category
  String selectedCategory = 'HIIT';

  // Categories
  final List<String> categories = ['HIIT', 'Yoga', 'Strength'];

  @override
  void initState() {
    super.initState();
    WorkoutService.instance.ensureWorkoutsSeeded().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // Header
              buildHeader(context),

              const SizedBox(height: 18),

              // Category Tabs (Pills)
              buildCategoryTabs(),

              const SizedBox(height: 18),

              // Workout List (Firestore-backed with offline/test fallback)
              Expanded(
                child: StreamBuilder<List<WorkoutPlan>>(
                  stream: WorkoutService.instance.watchAllWorkouts(),
                  builder: (context, snapshot) {
                    final allWorkouts =
                        snapshot.data ?? WorkoutService.defaultCatalog
                            .where((w) => !w.featured)
                            .toList();
                    final filtered = allWorkouts
                        .where((w) => w.category == selectedCategory)
                        .toList();

                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'No workouts available',
                          style: TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.only(top: 0, bottom: 20),
                      physics: const BouncingScrollPhysics(),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return buildWorkoutCard(context, workout: item);
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(height: 14);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          widget.showBottomNav ? const AppBottomNav(currentIndex: 1) : null,
    );
  }

  // ==========================================
  // HEADER (Matches Figma Workout tab or All Workouts)
  // ==========================================

  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        if (!widget.showBottomNav) ...[
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: cardColor,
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
          const SizedBox(width: 14),
        ],

        Text(
          widget.showBottomNav ? 'Workout' : 'All Workouts',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Merriweather Sans',
          ),
        ),
      ],
    );
  }

  // ==========================================
  // CATEGORY TABS (Matches Figma blue & dark pills)
  // ==========================================

  Widget buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: categories.map((category) {
          final bool isSelected = category == selectedCategory;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedCategory = category;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? blueColor : cardColor,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : inactiveTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ==========================================
  // WORKOUT CARD (Matches Figma 4x Card, AspectRatio & Radius)
  // ==========================================

  Widget buildWorkoutCard(
    BuildContext context, {
    required WorkoutPlan workout,
  }) {
    final title = workout.title;
    final exercises = workout.exercisesText;
    final duration = workout.durationText;
    final category = workout.category;
    final imagePath = workout.imagePath;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkoutOverviewScreen(
              workoutId: workout.id,
              title: title,
              description: workout.description,
              bannerImage: imagePath,
              duration: duration,
              exerciseCount: exercises,
              sectionTitle: workout.sectionTitle,
              exercises: workout.exercises,
            ),
          ),
        );
      },
      child: AspectRatio(
        aspectRatio: 235 / 130,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                imagePath,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFF1D1D1D),
                    child: const Center(
                      child: Icon(
                        Icons.fitness_center,
                        color: Colors.white24,
                        size: 40,
                      ),
                    ),
                  );
                },
              ),
              if (category == 'Yoga') ...[
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.transparent,
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontFamily: 'Merriweather Sans',
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        exercises,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        duration,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
