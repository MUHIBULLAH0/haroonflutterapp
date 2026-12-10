import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/firebase_auth_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../core/services/user_profile_service.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import '../../../core/widgets/image_picker_sheet.dart';
import '../../../core/widgets/user_avatar.dart';
import '../../auth/login/login_screen.dart';
import '../../member/progress/screens/progress_screen.dart';
import '../../notifications/screens/notification_screen.dart';
import 'change_password_screen.dart';
import 'edit_goal_screen.dart';
import 'legal_document_screen.dart';
import 'my_profile_screen.dart';
import 'subscription_details_screen.dart';
import 'subscription_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuthService _authService = FirebaseAuthService();

  late MyProfileData _profileData;
  String _selectedGoal = 'Gain Weight';
  bool _isSubscribed = false;
  bool _isUploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    final user = _authService.currentUser;
    final displayName = user?.displayName?.trim();
    final email = user?.email?.trim();

    _profileData = MyProfileData(
      username: (displayName != null && displayName.isNotEmpty)
          ? (displayName.startsWith('@') ? displayName : '@$displayName')
          : '@username345',
      email: (email != null && email.isNotEmpty)
          ? email
          : 'alikhan999@gmail.com',
      gender: 'Male',
      age: '22',
      weight: '78 kg',
      height: '5.8 feet',
    );
  }

  Future<void> _pickProfileImage({String? currentPhotoUrl}) async {
    if (_isUploadingPhoto) return;
    try {
      final hasCustom = (currentPhotoUrl?.isNotEmpty == true) ||
          (UserProfileService.instance.cachedPhotoUrl?.isNotEmpty == true);
      final bytes = await showAppImagePickerSheet(
        context,
        title: 'Update Profile Picture',
        canRemove: hasCustom,
        onRemove: () async {
          await UserProfileService.instance.removeProfilePhoto();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile picture removed')),
            );
          }
        },
      );
      if (bytes == null) return;

      if (mounted) setState(() => _isUploadingPhoto = true);
      final result =
          await UserProfileService.instance.updateProfilePhoto(bytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.savedToCloud
                ? 'Profile picture updated'
                : 'Picture updated locally (deploy firestore.rules to sync to Firebase)',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update picture: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _openMyProfile(
    MyProfileData currentData, {
    String? photoUrl,
    String? coverUrl,
  }) async {
    final updated = await Navigator.push<MyProfileData>(
      context,
      MaterialPageRoute(
        builder: (context) => MyProfileScreen(
          initialData: currentData,
          photoUrl: photoUrl,
          coverUrl: coverUrl,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        _profileData = updated;
      });
    }
  }

  Future<void> _openEditGoal(String currentGoal) async {
    final updatedGoal = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => EditGoalScreen(initialGoal: currentGoal),
      ),
    );
    if (updatedGoal != null && mounted) {
      setState(() {
        _selectedGoal = updatedGoal;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Goal updated to $updatedGoal')),
      );
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.84,
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Logout Account',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Merriweather Sans',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Are you sure you want to logout this account?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        _handleLogout();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF1E1E),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: AppColors.primaryBlue.withValues(alpha: 0.8),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Back',
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleLogout() async {
    await _authService.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfileData>(
      stream: UserProfileService.instance.watchUserProfile(),
      builder: (context, profileSnap) {
        final profile = profileSnap.data;
        final activeData = profile != null
            ? MyProfileData(
                username: profile.formattedHandle,
                email: profile.email,
                gender: profile.gender,
                age: '${profile.age}',
                weight: profile.formattedWeight,
                height: profile.formattedHeight,
              )
            : _profileData;
        final activeGoal = profile?.goal ?? _selectedGoal;
        final progressValue = '${profile?.progressPercent ?? 88}%';
        final stepsValue = '${profile?.steps ?? 2477} Steps';

        return StreamBuilder<SubscriptionDetails>(
          stream: SubscriptionService.instance.watchSubscription(),
          builder: (context, subSnap) {
            final isSubscribed =
                subSnap.data?.isActive ?? profile?.subscriptionActive ?? _isSubscribed;

            return Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // Banner + Cutout Avatar
                      _buildTopBanner(
                        context,
                        photoUrl: profile?.photoUrl,
                        coverUrl: profile?.coverUrl,
                      ),

                      const SizedBox(height: 8),

                      // Username & Email
                      Text(
                        activeData.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Merriweather Sans',
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        activeData.email,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Progress & Tracking Stats Row
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 42),
                        child: Row(
                          children: [
                            Expanded(
                              child: _buildStatPill(
                                label: 'Progress',
                                value: progressValue,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatPill(
                                label: 'Tracking',
                                value: stepsValue,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Settings Card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(18, 18, 16, 14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF18181A),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.04),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Setting',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Merriweather Sans',
                                ),
                              ),
                              const SizedBox(height: 12),
                              _buildSettingRow(
                                title: 'My Profile',
                                onTap: () => _openMyProfile(
                                  activeData,
                                  photoUrl: profile?.photoUrl,
                                  coverUrl: profile?.coverUrl,
                                ),
                              ),
                              _buildSettingRow(
                                title: 'Edit Goal',
                                tag: activeGoal,
                                onTap: () => _openEditGoal(activeGoal),
                              ),
                              _buildSettingRow(
                                title: 'Track Progress',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ProgressScreen(
                                        title: 'Track Progress',
                                      ),
                                    ),
                                  );
                                },
                              ),
                              _buildSettingRow(
                                title: 'Notification',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const NotificationScreen(),
                                    ),
                                  );
                                },
                              ),
                              _buildSettingRow(
                                title: 'Subscription',
                                tag: isSubscribed ? 'Active' : null,
                                onTap: () async {
                                  final result = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => isSubscribed
                                          ? const SubscriptionDetailsScreen()
                                          : const SubscriptionScreen(),
                                    ),
                                  );
                                  if (result != null && mounted) {
                                    setState(() {
                                      _isSubscribed = result;
                                    });
                                  }
                                },
                              ),
                              _buildSettingRow(
                                title: 'Change Password',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ChangePasswordScreen(),
                                    ),
                                  );
                                },
                              ),
                              _buildSettingRow(
                                title: 'Privacy Policy',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const PrivacyPolicyScreen(),
                                    ),
                                  );
                                },
                              ),
                              _buildSettingRow(
                                title: 'Terms & Condition',
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const TermsConditionScreen(),
                                    ),
                                  );
                                },
                              ),
                              _buildSettingRow(
                                title: 'Logout',
                                onTap: _showLogoutDialog,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: const AppBottomNav(currentIndex: 3),
            );
          },
        );
      },
    );
  }

  Widget _buildTopBanner(
    BuildContext context, {
    String? photoUrl,
    String? coverUrl,
  }) {
    final topPad = MediaQuery.of(context).padding.top;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: topPad > 0 ? topPad * 0.4 : 0,
            bottom: 14,
          ),
          child: AspectRatio(
            aspectRatio: 1024 / 628,
            child: UserCoverImage(coverUrl: coverUrl),
          ),
        ),
        Positioned(
          bottom: 0,
          child: GestureDetector(
            onTap: () => _pickProfileImage(currentPhotoUrl: photoUrl),
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.background,
                  ),
                  padding: const EdgeInsets.all(2),
                  child: ClipOval(
                    child: _isUploadingPhoto
                        ? const Center(
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          )
                        : UserAvatar(photoUrl: photoUrl),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: 0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.background,
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatPill({
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF19191B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.04),
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 9.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryBlue,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingRow({
    required String title,
    String? tag,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (tag != null) ...[
              const SizedBox(width: 10),
              Text(
                tag,
                style: const TextStyle(
                  color: AppColors.primaryBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              color: Colors.white70,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
