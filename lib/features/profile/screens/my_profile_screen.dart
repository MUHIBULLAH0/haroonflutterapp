import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/user_profile_service.dart';
import '../../../core/widgets/image_picker_sheet.dart';
import '../../../core/widgets/user_avatar.dart';

class MyProfileData {
  String username;
  String email;
  String gender;
  String age;
  String weight;
  String height;

  MyProfileData({
    required this.username,
    required this.email,
    required this.gender,
    required this.age,
    required this.weight,
    required this.height,
  });
}

class MyProfileScreen extends StatefulWidget {
  final MyProfileData initialData;
  final bool startInEditMode;
  final String? photoUrl;
  final String? coverUrl;

  const MyProfileScreen({
    super.key,
    required this.initialData,
    this.startInEditMode = false,
    this.photoUrl,
    this.coverUrl,
  });

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  late bool isEditing;
  bool _isUploadingPhoto = false;
  String? _photoUrl;
  String? _coverUrl;

  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController genderController;
  late TextEditingController ageController;
  late TextEditingController weightController;
  late TextEditingController heightController;

  @override
  void initState() {
    super.initState();
    isEditing = widget.startInEditMode;
    _photoUrl = widget.photoUrl;
    _coverUrl = widget.coverUrl;
    usernameController = TextEditingController(
      text: widget.initialData.username,
    );
    emailController = TextEditingController(text: widget.initialData.email);
    genderController = TextEditingController(text: widget.initialData.gender);
    ageController = TextEditingController(text: widget.initialData.age);
    weightController = TextEditingController(text: widget.initialData.weight);
    heightController = TextEditingController(text: widget.initialData.height);
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    genderController.dispose();
    ageController.dispose();
    weightController.dispose();
    heightController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    if (_isUploadingPhoto) return;
    try {
      final hasCustom = (_photoUrl?.isNotEmpty == true) ||
          (UserProfileService.instance.cachedPhotoUrl?.isNotEmpty == true);
      final bytes = await showAppImagePickerSheet(
        context,
        title: 'Update Profile Picture',
        canRemove: hasCustom,
        onRemove: () async {
          await UserProfileService.instance.removeProfilePhoto();
          if (mounted) {
            setState(() => _photoUrl = null);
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
      setState(() {
        _photoUrl = result.dataUrl;
      });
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

  Future<void> _pickCoverImage() async {
    if (_isUploadingPhoto) return;
    try {
      final bytes = await showAppImagePickerSheet(
        context,
        title: 'Update Cover Banner',
        maxSize: 512,
        imageQuality: 55,
      );
      if (bytes == null) return;

      if (mounted) setState(() => _isUploadingPhoto = true);
      final result = await UserProfileService.instance.updateCoverPhoto(bytes);
      if (!mounted) return;
      setState(() {
        _coverUrl = result.dataUrl;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.savedToCloud
                ? 'Cover banner updated'
                : 'Cover updated locally (deploy firestore.rules to sync to Firebase)',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update cover: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _saveProfile() async {
    try {
      await UserProfileService.instance.updateProfile(
        username: usernameController.text,
        email: emailController.text,
        gender: genderController.text,
        ageText: ageController.text,
        weightText: weightController.text,
        heightText: heightController.text,
      );
      if (!mounted) return;
      setState(() {
        isEditing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update profile: $e')),
      );
    }
  }

  void _navigateBack() {
    Navigator.pop(
      context,
      MyProfileData(
        username: usernameController.text.trim().isEmpty
            ? widget.initialData.username
            : usernameController.text.trim(),
        email: emailController.text.trim().isEmpty
            ? widget.initialData.email
            : emailController.text.trim(),
        gender: genderController.text.trim(),
        age: ageController.text.trim(),
        weight: weightController.text.trim(),
        height: heightController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _navigateBack();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Top Banner with cutout avatar + overlay header
                _buildTopBanner(context),

                const SizedBox(height: 14),

                // Profile Fields + Optional Update Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      _buildProfileField(
                        controller: usernameController,
                        hint: 'Username',
                      ),
                      const SizedBox(height: 12),
                      _buildProfileField(
                        controller: emailController,
                        hint: 'Email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileField(
                        controller: genderController,
                        hint: 'Gender',
                      ),
                      const SizedBox(height: 12),
                      _buildProfileField(
                        controller: ageController,
                        hint: 'Age',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      _buildProfileField(
                        controller: weightController,
                        hint: 'Weight',
                      ),
                      const SizedBox(height: 12),
                      _buildProfileField(
                        controller: heightController,
                        hint: 'Height',
                      ),
                      if (isEditing) ...[
                        const SizedBox(height: 26),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _saveProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                            child: const Text(
                              'Update',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBanner(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Banner image with bottom space so avatar stays inside hit-test bounds
        Padding(
          padding: EdgeInsets.only(
            top: topPad > 0 ? topPad * 0.4 : 0,
            bottom: 18,
          ),
          child: AspectRatio(
            aspectRatio: 1024 / 628,
            child: UserCoverImage(coverUrl: _coverUrl),
          ),
        ),

        // Subtle top gradient for header readability
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topPad + 64,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Header Row (< My Profile + Top-Right Edit Button)
        Positioned(
          top: topPad + 10,
          left: 14,
          right: 14,
          child: Row(
            children: [
              GestureDetector(
                onTap: _navigateBack,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'My Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Merriweather Sans',
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  setState(() {
                    isEditing = !isEditing;
                  });
                },
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Blue edit badge on banner bottom-right in Edit mode
        if (isEditing)
          Positioned(
            bottom: 26,
            right: 16,
            child: GestureDetector(
              onTap: _pickCoverImage,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                  size: 15,
                ),
              ),
            ),
          ),

        // Circular Profile Avatar nested inside banner cutout (inside Stack bounds)
        Positioned(
          bottom: 0,
          child: GestureDetector(
            onTap: _pickProfileImage,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 66,
                  height: 66,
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
                        : UserAvatar(photoUrl: _photoUrl),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _pickProfileImage,
                    child: Container(
                      width: 22,
                      height: 22,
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
                        size: 12,
                      ),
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

  Widget _buildProfileField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: const Color(0xFF171719),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        enabled: isEditing,
        keyboardType: keyboardType,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
