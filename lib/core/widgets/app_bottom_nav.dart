import 'package:flutter/material.dart';
import '../../features/community/screens/community_screen.dart';
import '../../features/member/my_workouts/screens/all_workouts_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../constants/app_colors.dart';

/// Shared bottom navigation bar used across main top-level tabs:
/// 0 = Home, 1 = Workouts, 2 = Community, 3 = Profile.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
  });

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;

    if (index == 0) {
      Navigator.popUntil(context, (route) => route.isFirst);
      return;
    }

    Widget destination;
    if (index == 1) {
      destination = const AllWorkoutsScreen(showBottomNav: true);
    } else if (index == 2) {
      destination = const CommunityScreen();
    } else {
      destination = const ProfileScreen();
    }

    if (currentIndex == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => destination),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => destination),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      height: 45,
      decoration: BoxDecoration(
        color: AppColors.cardColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavIcon(
            context,
            index: 0,
            icon: currentIndex == 0 ? Icons.home_filled : Icons.home_outlined,
          ),
          _buildNavIcon(
            context,
            index: 1,
            icon: Icons.fitness_center,
          ),
          _buildNavIcon(
            context,
            index: 2,
            icon: currentIndex == 2 ? Icons.groups : Icons.groups_outlined,
          ),
          _buildNavIcon(
            context,
            index: 3,
            icon: currentIndex == 3 ? Icons.person : Icons.person_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildNavIcon(
    BuildContext context, {
    required int index,
    required IconData icon,
  }) {
    final selected = index == currentIndex;

    return GestureDetector(
      onTap: () => _onTap(context, index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(
          icon,
          color: selected ? Colors.white : Colors.white54,
          size: 18,
        ),
      ),
    );
  }
}
