import 'package:flutter/material.dart';
import '../../core/services/home_firestore_service.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/user_avatar.dart';
import '../notifications/screens/notification_screen.dart';
import '../profile/screens/profile_screen.dart';
import 'my_workouts/screens/workout_overview_screen.dart';
import 'my_workouts/screens/all_workouts_screen.dart';
import 'progress/screens/progress_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color backgroundColor = Color(0xFF111111);
  static const Color cardColor = Color(0xFF1C1C1C);
  static const Color blueColor = Color(0xFF2196F3);

  late final List<DateTime> _weekDates;
  int _selectedDayIndex = 0;
  int _selectedStatIndex = -1;

  String get _selectedDateKey =>
      HomeFirestoreService.formatDateKey(_weekDates[_selectedDayIndex]);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday % 7));
    _weekDates = List.generate(
      7,
      (i) => DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day + i),
    );
    _selectedDayIndex = now.weekday % 7;
    HomeFirestoreService.instance.ensureHomeDataInitialized().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Header
              buildHeader(context),

              const SizedBox(height: 22),

              // Weekly Calendar
              buildCalendar(),

              const SizedBox(height: 15),

              // Workout Statistics
              buildStatistics(),

              const SizedBox(height: 25),

              // Continue Workout Heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Continue Workout",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Merriweather Sans',
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AllWorkoutsScreen(),
                        ),
                      );
                    },
                    child: Text(
                      "View All",
                      style: TextStyle(
                        color: blueColor,
                        fontFamily: 'Merriweather Sans',
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 13),

              // Workout Image Card
              buildWorkoutCard(context),

              const SizedBox(height: 14),

              // Track Progress
              buildProgressCard(context),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),

      // Bottom Navigation
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }

  // 1. PROFILE HEADER
  Widget buildHeader(BuildContext context) {
    return StreamBuilder<HomeUserData>(
      stream: HomeFirestoreService.instance.watchUserSummary(),
      builder: (context, snapshot) {
        final userName = snapshot.data?.displayName ?? 'Ali Khan';

        return Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: blueColor, width: 2),
                    ),
                    child: ClipOval(
                      child: UserAvatar(
                        photoUrl: snapshot.data?.photoUrl,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Good morning",
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 8,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Spacer(),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationScreen(),
                  ),
                );
              },
              child: CircleAvatar(
                radius: 16,
                backgroundColor: cardColor,
                child: const Icon(
                  Icons.notifications_none,
                  color: Colors.white,
                  size: 17,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 2. WEEKLY CALENDAR
  Widget buildCalendar() {
    const List<String> shortDays = ["S", "M", "T", "W", "T", "F", "S"];
    const List<String> fullDays = [
      "Sun",
      "Mon",
      "Tue",
      "Wed",
      "Thu",
      "Fri",
      "Sat",
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final bool selected = index == _selectedDayIndex;
        final String dateLabel = _weekDates[index].day.toString();

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedDayIndex = index;
            });
          },
          child: Container(
            width: 36,
            height: 54,
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              color: selected ? blueColor : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selected ? fullDays[index] : shortDays[index],
                  style: TextStyle(
                    color: selected ? Colors.white : Colors.white54,
                    fontSize: 9,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    dateLabel,
                    style: const TextStyle(
                      color: blueColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  // 3. STATISTICS CARDS
  Widget buildStatistics() {
    return StreamBuilder<DailyStatsData>(
      stream: HomeFirestoreService.instance.watchDailyStats(_selectedDateKey),
      builder: (context, snapshot) {
        final stats = snapshot.data ??
            const DailyStatsData(completedWorkouts: 0, steps: 0, calories: 0);

        return SizedBox(
          height: 118,
          child: Row(
            children: [
              // Completed Workouts
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedStatIndex = 0;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(25),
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
                          size: 30,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          '${stats.completedWorkouts}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const Text(
                          "Completed\nWorkouts",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 9),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Steps and Calories
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: buildSmallStatCard(
                        icon: Icons.directions_walk,
                        value: stats.formattedSteps,
                        label: "Steps",
                        showBorder: _selectedStatIndex == 1,
                        onTap: () {
                          setState(() {
                            _selectedStatIndex = 1;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 8),

                    Expanded(
                      child: buildSmallStatCard(
                        icon: Icons.local_fire_department,
                        value: stats.formattedCalories,
                        label: "Calories",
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
      },
    );
  }

  // Small Statistics Card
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
        width: double.infinity,
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: showBorder ? Border.all(color: blueColor, width: 2) : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),

            const SizedBox(width: 8),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 4. WORKOUT IMAGE CARD
  Widget buildWorkoutCard(BuildContext context) {
    return StreamBuilder<FeaturedWorkoutData>(
      stream: HomeFirestoreService.instance.watchFeaturedWorkout(),
      builder: (context, snapshot) {
        final workout = snapshot.data ?? HomeFirestoreService.defaultWorkout;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => WorkoutOverviewScreen(
                  workoutId: workout.id,
                  title: workout.title.replaceAll('\n', ' '),
                  description: workout.description,
                  bannerImage: workout.imageAsset,
                  duration: '${workout.durationMinutes} Mints',
                  exerciseCount: '${workout.exerciseCount} Exercise',
                  exercises: workout.exercises,
                ),
              ),
            );
          },
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              image: DecorationImage(
                image: AssetImage(workout.imageAsset),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Merriweather Sans',
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "${workout.exerciseCount} Exercise",
                    style: const TextStyle(color: Colors.white, fontSize: 9),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "${workout.durationMinutes} Mints",
                    style: const TextStyle(color: Colors.white, fontSize: 9),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // 5. TRACK PROGRESS CARD
  Widget buildProgressCard(BuildContext context) {
    return StreamBuilder<HomeUserData>(
      stream: HomeFirestoreService.instance.watchUserSummary(),
      builder: (context, snapshot) {
        final progressPercent = snapshot.data?.progressPercent ?? 45;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProgressScreen(),
              ),
            );
          },
          child: Container(
            height: 65,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Icon(Icons.bar_chart, color: Colors.white, size: 30),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Track Progress",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        "You're making serious progress —\n"
                        "further than $progressPercent% of users!",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 14,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
