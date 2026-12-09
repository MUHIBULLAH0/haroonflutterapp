import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_profile_service.dart';
import '../../member/homescreen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  int currentStep = 0;

  String? gender;
  String? selectedGoal = 'Lose Weight';
  bool showGoalCards = true;
  String? activityLevel;
  bool showActivityMenu = true;

  String weightUnit = 'Kg';
  String heightUnit = 'Cm';

  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();

  final List<Map<String, String?>> _goals = const [
    {'title': 'Lose Weight', 'image': 'assets/images/avatars/goal_lose_weight.jpg'},
    {'title': 'Gain Weight', 'image': 'assets/images/avatars/goal_gain_weight.jpg'},
    {'title': 'Build Muscle', 'image': 'assets/images/avatars/goal_build_muscle.jpg'},
  ];

  final List<String> _activities = const [
    'Sedentary',
    'Light',
    'Moderate',
    'Active',
    'Very Active',
  ];

  @override
  void dispose() {
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (currentStep == 0) {
      if (gender == null ||
          ageController.text.trim().isEmpty ||
          weightController.text.trim().isEmpty ||
          heightController.text.trim().isEmpty) {
        _showMessage('Please complete all information.');
        return;
      }
      if (int.tryParse(ageController.text.trim()) == null ||
          double.tryParse(weightController.text.trim()) == null ||
          double.tryParse(heightController.text.trim()) == null) {
        _showMessage('Please enter valid numeric values.');
        return;
      }
    }

    if (currentStep == 1 && selectedGoal == null) {
      _showMessage('Please select your fitness goal.');
      return;
    }

    if (currentStep == 2 && activityLevel == null) {
      _showMessage('Please select your physical activity level.');
      return;
    }

    if (currentStep < 2) {
      setState(() => currentStep++);
    } else {
      await UserProfileService.instance.saveProfileSetup(
        gender: gender!,
        age: int.parse(ageController.text.trim()),
        weight: double.parse(weightController.text.trim()),
        weightUnit: weightUnit,
        height: double.parse(heightController.text.trim()),
        heightUnit: heightUnit,
        goal: selectedGoal!,
        activityLevel: activityLevel!,
      );
      if (!mounted) return;
      _showMessage('Profile setup completed!');
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Profile Setup',
                style: TextStyle(
                  fontFamily: 'Merriweather Sans',
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 18),

              // 3-Step Indicator (Info -> Goals -> Others)
              _buildProgressIndicator(),

              const SizedBox(height: 26),

              // Current Step Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: _buildCurrentStep(),
                ),
              ),

              const SizedBox(height: 16),

              // Full-width Blue Continue CTA Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Row(
      children: [
        _buildStepItem(0, 'Info'),
        _buildProgressLine(0),
        _buildStepItem(1, 'Goals'),
        _buildProgressLine(1),
        _buildStepItem(2, 'Others'),
      ],
    );
  }

  Widget _buildStepItem(int step, String title) {
    final bool completed = currentStep > step;
    final bool active = currentStep == step;
    final String stepNumber = '0${step + 1}';

    return GestureDetector(
      onTap: step < currentStep ? () => setState(() => currentStep = step) : null,
      child: Column(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed ? Colors.white : Colors.transparent,
              border: Border.all(
                color: Colors.white,
                width: active ? 4.5 : 1.2,
              ),
            ),
            alignment: Alignment.center,
            child: completed
                ? const Icon(Icons.check, size: 13, color: Colors.black)
                : (!active
                    ? Text(
                        stepNumber,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              color: (active || completed) ? Colors.white : Colors.white70,
              fontSize: 10,
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressLine(int step) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        height: 1,
        color: currentStep > step ? Colors.white : Colors.white54,
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (currentStep) {
      case 0:
        return _buildInfoStep();
      case 1:
        return _buildGoalsStep();
      case 2:
        return _buildOthersStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ==========================================
  // STEP 1: INFO
  // ==========================================
  Widget _buildInfoStep() {
    return Column(
      children: [
        _buildPillDropdown(
          hint: 'Gender',
          value: gender,
          items: const ['Male', 'Female', 'Other'],
          onChanged: (value) => setState(() => gender = value),
        ),
        const SizedBox(height: 14),
        _buildPillTextField(
          hint: 'Age',
          controller: ageController,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 14),
        _buildMeasurementField(
          hint: 'Weight',
          controller: weightController,
          firstUnit: 'Kg',
          secondUnit: 'Lbs',
          selectedUnit: weightUnit,
          onUnitChanged: (val) => setState(() => weightUnit = val),
        ),
        const SizedBox(height: 14),
        _buildMeasurementField(
          hint: 'Height',
          controller: heightController,
          firstUnit: 'Feet',
          secondUnit: 'Cm',
          selectedUnit: heightUnit,
          onUnitChanged: (val) => setState(() => heightUnit = val),
        ),
      ],
    );
  }

  // ==========================================
  // STEP 2: GOALS (Goal selector + 3 Visual Cards)
  // ==========================================
  Widget _buildGoalsStep() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => showGoalCards = !showGoalCards),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF171719),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedGoal ?? 'Goal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                Icon(
                  showGoalCards
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white70,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (showGoalCards)
          ..._goals.map((goal) {
          final title = goal['title']!;
          final imagePath = goal['image'];
          final isSelected = selectedGoal == title;

          return GestureDetector(
            onTap: () => setState(() => selectedGoal = title),
            child: Container(
              height: 132,
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF18181A),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryBlue
                      : Colors.white.withValues(alpha: 0.05),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imagePath != null)
                    Image.asset(
                      imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  if (imagePath != null)
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.65),
                          ],
                          stops: const [0.45, 1.0],
                        ),
                      ),
                    ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        title,
                        style: TextStyle(
                          color: (imagePath != null || isSelected)
                              ? Colors.white
                              : Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  // ==========================================
  // STEP 3: OTHERS (Physical Activity Level)
  // ==========================================
  Widget _buildOthersStep() {
    return Column(
      children: [
        GestureDetector(
          onTap: () => setState(() => showActivityMenu = !showActivityMenu),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF171719),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  activityLevel ?? 'Physical Activity Level',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
                Icon(
                  showActivityMenu
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white70,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (showActivityMenu) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF232325),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _activities.map((level) {
                final isSelected = activityLevel == level;
                return InkWell(
                  onTap: () {
                    setState(() {
                      activityLevel = level;
                    });
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 11,
                    ),
                    color: isSelected
                        ? AppColors.primaryBlue.withValues(alpha: 0.16)
                        : Colors.transparent,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          level,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.primaryBlue
                                : Colors.white,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check,
                            color: AppColors.primaryBlue,
                            size: 16,
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPillDropdown({
    required String hint,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF171719),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF232325),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: Colors.white70,
            size: 20,
          ),
          hint: Text(
            hint,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          style: const TextStyle(color: Colors.white, fontSize: 12),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildPillTextField({
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0xFF171719),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontSize: 12),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white70, fontSize: 12),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }

  Widget _buildMeasurementField({
    required String hint,
    required TextEditingController controller,
    required String firstUnit,
    required String secondUnit,
    required String selectedUnit,
    required ValueChanged<String> onUnitChanged,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF171719),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white, fontSize: 12),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white70, fontSize: 12),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          _buildUnitChip(
            firstUnit,
            selectedUnit == firstUnit,
            () => onUnitChanged(firstUnit),
          ),
          const SizedBox(width: 6),
          _buildUnitChip(
            secondUnit,
            selectedUnit == secondUnit,
            () => onUnitChanged(secondUnit),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? Colors.white : const Color(0xFF111111),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : Colors.white54,
            fontSize: 9.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
