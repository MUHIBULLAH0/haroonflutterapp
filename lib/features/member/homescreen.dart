import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/app_bottom_nav.dart';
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

  int _selectedDayIndex = 2;
  int _selectedStatIndex = -1;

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
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName?.trim();
    final userName = (displayName != null && displayName.isNotEmpty)
        ? displayName
        : 'Ali Khan';

    return Row(
      children: [
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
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
                  child: Image.asset(
                    'assets/images/avatars/profile.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.person, color: Colors.white);
                    },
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
    const List<String> dates = ["16", "17", "18", "19", "20", "21", "22"];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (index) {
        final bool selected = index == _selectedDayIndex;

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
                    dates[index],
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
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fitness_center, color: Colors.white, size: 30),

                    SizedBox(height: 8),

                    Text(
                      "24",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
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
                    value: "12.9k",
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
                    value: "789 Kcal",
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
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WorkoutOverviewScreen(),
          ),
        );
      },
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          image: const DecorationImage(
            image: AssetImage('assets/images/workouts/workout.png'),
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
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Flexibility +\nRecovery",
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Merriweather Sans',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              Text(
                "12 Exercise",
                style: TextStyle(color: Colors.white, fontSize: 9),
              ),
              SizedBox(height: 5),
              Text(
                "58 Mints",
                style: TextStyle(color: Colors.white, fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 5. TRACK PROGRESS CARD
  Widget buildProgressCard(BuildContext context) {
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

            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Track Progress",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Merriweather Sans',
                    ),
                  ),

                  SizedBox(height: 3),

                  Text(
                    "You're making serious progress —\n"
                    "further than 45% of users!",
                    style: TextStyle(color: Colors.white70, fontSize: 8),
                  ),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 14),
          ],
        ),
      ),
    );
  }
}
