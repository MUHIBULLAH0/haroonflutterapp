import 'package:flutter/material.dart';
import '../../../../core/widgets/app_bottom_nav.dart';
import '../models/workout_model.dart';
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

  // Workout Data matching Figma exactly
  final List<Map<String, String>> workouts = [
    {
      'title': 'Fat Burners',
      'exercises': '12 Exercise',
      'duration': '45 Mints',
      'category': 'HIIT',
      'image': 'assets/images/workouts/fat_burners.png',
    },
    {
      'title': 'Blaze Burn',
      'exercises': '12 Exercise',
      'duration': '58 Mints',
      'category': 'HIIT',
      'image': 'assets/images/workouts/blaze_burn.png',
    },
    {
      'title': 'Fire Up Fat Loss',
      'exercises': '12 Exercise',
      'duration': '58 Mints',
      'category': 'HIIT',
      'image': 'assets/images/workouts/fire_up_fat_loss.png',
    },
    {
      'title': 'Flow & Flex',
      'exercises': '12 Exercise',
      'duration': '45 Mints',
      'category': 'Yoga',
      'image': 'assets/images/workouts/yoga_flow_and_flex.png',
    },
    {
      'title': 'Zen Stretch',
      'exercises': '12 Exercise',
      'duration': '58 Mints',
      'category': 'Yoga',
      'image': 'assets/images/workouts/yoga_zen_stretch.png',
    },
    {
      'title': 'Yoga Fusion',
      'exercises': '12 Exercise',
      'duration': '58 Mints',
      'category': 'Yoga',
      'image': 'assets/images/workouts/yoga_fusion.png',
    },
    {
      'title': 'Lower Body Workout',
      'exercises': '12 Exercise',
      'duration': '34 Mints',
      'category': 'Strength',
      'image': 'assets/images/workouts/strength_squat.png',
    },
    {
      'title': 'Blaze Burn',
      'exercises': '12 Exercise',
      'duration': '58 Mints',
      'category': 'Strength',
      'image': 'assets/images/workouts/strength_cable.png',
    },
    {
      'title': 'Fire Up Fat Loss',
      'exercises': '12 Exercise',
      'duration': '58 Mints',
      'category': 'Strength',
      'image': 'assets/images/workouts/strength_crossover.png',
    },
  ];

  // Filter Workouts
  List<Map<String, String>> get filteredWorkouts {
    return workouts
        .where((workout) => workout['category'] == selectedCategory)
        .toList();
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

              // Workout List
              Expanded(
                child: filteredWorkouts.isEmpty
                    ? const Center(
                        child: Text(
                          'No workouts available',
                          style: TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(top: 0, bottom: 20),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredWorkouts.length,
                        itemBuilder: (context, index) {
                          final item = filteredWorkouts[index];

                          return buildWorkoutCard(
                            context,
                            title: item['title']!,
                            exercises: item['exercises']!,
                            duration: item['duration']!,
                            category: item['category']!,
                            imagePath: item['image']!,
                          );
                        },
                        separatorBuilder: (context, index) {
                          return const SizedBox(height: 14);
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
    required String title,
    required String exercises,
    required String duration,
    required String category,
    required String imagePath,
  }) {
    final bool isStrength = category == 'Strength';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => isStrength
                ? WorkoutOverviewScreen(
                    title: WorkoutSessionData.strengthTitle,
                    description: WorkoutSessionData.strengthDescription,
                    bannerImage: imagePath,
                    duration: duration,
                    exerciseCount: exercises,
                    sectionTitle: 'Workout',
                    exercises: WorkoutSessionData.getStrengthExercises(),
                  )
                : WorkoutOverviewScreen(
                    title: title,
                    bannerImage: imagePath,
                    duration: duration,
                    exerciseCount: exercises,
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
