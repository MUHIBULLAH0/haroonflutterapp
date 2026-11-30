import 'package:flutter/material.dart';
import 'workout_overview_screen.dart';

class AllWorkoutsScreen extends StatefulWidget {
  const AllWorkoutsScreen({super.key});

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
      'title': 'Morning Flow',
      'exercises': '10 Exercise',
      'duration': '30 Mints',
      'category': 'Yoga',
      'image': 'assets/images/workouts/yoga.png',
    },
    {
      'title': 'Power Yoga',
      'exercises': '12 Exercise',
      'duration': '40 Mints',
      'category': 'Yoga',
      'image': 'assets/images/workouts/power_yoga.png',
    },
    {
      'title': 'Full Body Strength',
      'exercises': '10 Exercise',
      'duration': '45 Mints',
      'category': 'Strength',
      'image': 'assets/images/workouts/full_body_strength.png',
    },
    {
      'title': 'Muscle Builder',
      'exercises': '12 Exercise',
      'duration': '50 Mints',
      'category': 'Strength',
      'image': 'assets/images/workouts/muscle_builder.png',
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
    );
  }

  // ==========================================
  // HEADER (Matches Figma dark square button + title)
  // ==========================================

  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.chevron_left,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),

        const SizedBox(width: 14),

        const Text(
          'All Workouts',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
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
    required String imagePath,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WorkoutOverviewScreen(),
          ),
        );
      },
      child: AspectRatio(
        aspectRatio: 235 / 130,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: Image.asset(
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
        ),
      ),
    );
  }
}
