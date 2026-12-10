import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Full user profile model backed by Firestore `users/{uid}`.
class UserProfileData {
  final String uid;
  final String username;
  final String displayName;
  final String email;
  final String gender;
  final int age;
  final double weight;
  final String weightUnit;
  final double height;
  final String heightUnit;
  final String goal;
  final String activityLevel;
  final bool profileCompleted;
  final int completedWorkouts;
  final int steps;
  final int calories;
  final int progressPercent;
  final int points;
  final bool subscriptionActive;
  final String? subscriptionPlan;
  final String? photoUrl;
  final String? coverUrl;

  const UserProfileData({
    required this.uid,
    required this.username,
    required this.displayName,
    required this.email,
    required this.gender,
    required this.age,
    required this.weight,
    required this.weightUnit,
    required this.height,
    required this.heightUnit,
    required this.goal,
    required this.activityLevel,
    required this.profileCompleted,
    required this.completedWorkouts,
    required this.steps,
    required this.calories,
    required this.progressPercent,
    required this.points,
    required this.subscriptionActive,
    this.subscriptionPlan,
    this.photoUrl,
    this.coverUrl,
  });

  String get formattedWeight {
    final w = weight == weight.roundToDouble()
        ? weight.toInt().toString()
        : weight.toStringAsFixed(1);
    return '$w ${weightUnit.toLowerCase()}';
  }

  String get formattedHeight {
    final h = height == height.roundToDouble()
        ? height.toInt().toString()
        : height.toStringAsFixed(1);
    return '$h ${heightUnit.toLowerCase()}';
  }

  String get formattedHandle {
    final base = username.isNotEmpty ? username : displayName;
    if (base.isEmpty) return '@username';
    return base.startsWith('@') ? base : '@$base';
  }

  factory UserProfileData.fallback({User? user}) {
    final rawName = user?.displayName?.trim() ?? '';
    final cleanName = rawName.isNotEmpty ? rawName : 'Ali Khan';
    final handle = cleanName.startsWith('@')
        ? cleanName
        : '@${cleanName.toLowerCase().replaceAll(RegExp(r'\s+'), '')}';
    return UserProfileData(
      uid: user?.uid ?? '',
      username: handle,
      displayName: cleanName,
      email: (user?.email?.trim().isNotEmpty == true)
          ? user!.email!.trim()
          : 'alikhan999@gmail.com',
      gender: 'Male',
      age: 22,
      weight: 78,
      weightUnit: 'kg',
      height: 5.8,
      heightUnit: 'feet',
      goal: 'Gain Weight',
      activityLevel: 'Moderate',
      profileCompleted: false,
      completedWorkouts: 0,
      steps: 0,
      calories: 0,
      progressPercent: 45,
      points: 0,
      subscriptionActive: false,
      subscriptionPlan: null,
      photoUrl: user?.photoURL?.trim(),
      coverUrl: null,
    );
  }

  factory UserProfileData.fromMap(Map<String, dynamic> data, {User? user}) {
    final fallback = UserProfileData.fallback(user: user);
    final rawDisplay = (data['displayName'] as String?)?.trim();
    final rawUsername = (data['username'] as String?)?.trim();
    final storedPhoto =
        ((data['photoUrl'] as String?) ?? (data['photoURL'] as String?))?.trim();
    final effectivePhoto =
        (storedPhoto != null && storedPhoto.isNotEmpty) ? storedPhoto : fallback.photoUrl;
    final storedCover = (data['coverUrl'] as String?)?.trim();
    final display =
        (rawDisplay != null && rawDisplay.isNotEmpty) ? rawDisplay : fallback.displayName;
    final uname = (rawUsername != null && rawUsername.isNotEmpty)
        ? rawUsername
        : (display.startsWith('@')
            ? display
            : '@${display.toLowerCase().replaceAll(RegExp(r'\s+'), '')}');

    return UserProfileData(
      uid: (data['uid'] as String?) ?? fallback.uid,
      username: uname,
      displayName: display,
      email: (data['email'] as String?)?.trim().isNotEmpty == true
          ? (data['email'] as String).trim()
          : fallback.email,
      gender: (data['gender'] as String?)?.trim().isNotEmpty == true
          ? (data['gender'] as String).trim()
          : fallback.gender,
      age: (data['age'] as num?)?.toInt() ?? fallback.age,
      weight: (data['weight'] as num?)?.toDouble() ?? fallback.weight,
      weightUnit: (data['weightUnit'] as String?)?.trim().isNotEmpty == true
          ? (data['weightUnit'] as String).trim()
          : fallback.weightUnit,
      height: (data['height'] as num?)?.toDouble() ?? fallback.height,
      heightUnit: (data['heightUnit'] as String?)?.trim().isNotEmpty == true
          ? (data['heightUnit'] as String).trim()
          : fallback.heightUnit,
      goal: (data['goal'] as String?)?.trim().isNotEmpty == true
          ? (data['goal'] as String).trim()
          : fallback.goal,
      activityLevel: (data['activityLevel'] as String?)?.trim().isNotEmpty == true
          ? (data['activityLevel'] as String).trim()
          : fallback.activityLevel,
      profileCompleted: (data['profileCompleted'] as bool?) ?? false,
      completedWorkouts: (data['completedWorkouts'] as num?)?.toInt() ?? 0,
      steps: (data['steps'] as num?)?.toInt() ?? 0,
      calories: (data['calories'] as num?)?.toInt() ?? 0,
      progressPercent:
          ((data['progressPercent'] as num?)?.toInt() ?? 45).clamp(0, 100),
      points: (data['points'] as num?)?.toInt() ?? 0,
      subscriptionActive: (data['subscriptionActive'] as bool?) ?? false,
      subscriptionPlan: data['subscriptionPlan'] as String?,
      photoUrl: effectivePhoto,
      coverUrl: (storedCover != null && storedCover.isNotEmpty) ? storedCover : null,
    );
  }
}

/// Stores and syncs the current user's profile setup, profile edits, and goal
/// with Firestore (`users/{uid}`) and `leaderboard/{uid}`.
class UserProfileService extends ChangeNotifier {
  UserProfileService._();

  static final UserProfileService instance = UserProfileService._();

  final Set<String> _completedUids = <String>{};
  final Map<String, String> _cachedPhotoByUid = <String, String>{};
  final Map<String, String> _cachedCoverByUid = <String, String>{};

  String? gender;
  int? age;
  double? weight;
  String weightUnit = 'Kg';
  double? height;
  String heightUnit = 'Cm';
  String goal = 'Gain Weight';
  String? activityLevel;

  String? get cachedPhotoUrl {
    final uid = _currentUser?.uid ?? 'guest';
    return _cachedPhotoByUid[uid];
  }

  String? get cachedCoverUrl {
    final uid = _currentUser?.uid ?? 'guest';
    return _cachedCoverByUid[uid];
  }

  void clearSessionCache() {
    _cachedPhotoByUid.clear();
    _cachedCoverByUid.clear();
    notifyListeners();
  }

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  bool isCompletedForCurrentUser() {
    final user = _currentUser;
    if (user == null) return false;
    return _completedUids.contains(user.uid);
  }

  /// Checks Firestore `users/{uid}.profileCompleted` for returning users on login.
  Future<bool> checkProfileCompleted() async {
    final user = _currentUser;
    if (user == null) return false;
    if (_completedUids.contains(user.uid)) return true;

    try {
      final snap = await _db.collection('users').doc(user.uid).get();
      final data = snap.data();
      final completed = (data?['profileCompleted'] as bool?) ?? false;
      if (completed) {
        _completedUids.add(user.uid);
        _cacheFromMap(data!);
        notifyListeners();
      }
      return completed;
    } catch (_) {
      return _completedUids.contains(user.uid);
    }
  }

  void _cacheFromMap(Map<String, dynamic> data) {
    gender = (data['gender'] as String?) ?? gender;
    age = (data['age'] as num?)?.toInt() ?? age;
    weight = (data['weight'] as num?)?.toDouble() ?? weight;
    weightUnit = (data['weightUnit'] as String?) ?? weightUnit;
    height = (data['height'] as num?)?.toDouble() ?? height;
    heightUnit = (data['heightUnit'] as String?) ?? heightUnit;
    goal = (data['goal'] as String?) ?? goal;
    activityLevel = (data['activityLevel'] as String?) ?? activityLevel;
  }

  Stream<UserProfileData> watchUserProfile() {
    final user = _currentUser;
    if (user == null) {
      return Stream.value(UserProfileData.fallback());
    }

    return _db.collection('users').doc(user.uid).snapshots().map((snap) {
      final data = snap.data();
      if (data == null) {
        return UserProfileData.fallback(user: user);
      }
      _cacheFromMap(data);
      if (data['profileCompleted'] == true) {
        _completedUids.add(user.uid);
      }
      return UserProfileData.fromMap(data, user: user);
    });
  }

  Future<void> saveProfileSetup({
    required String gender,
    required int age,
    required double weight,
    required String weightUnit,
    required double height,
    required String heightUnit,
    required String goal,
    required String activityLevel,
  }) async {
    this.gender = gender;
    this.age = age;
    this.weight = weight;
    this.weightUnit = weightUnit;
    this.height = height;
    this.heightUnit = heightUnit;
    this.goal = goal;
    this.activityLevel = activityLevel;

    final user = _currentUser;
    if (user != null) {
      _completedUids.add(user.uid);
      final rawName = user.displayName?.trim() ?? '';
      final displayName = rawName.isNotEmpty ? rawName : 'Member';
      final handle = displayName.startsWith('@')
          ? displayName
          : '@${displayName.toLowerCase().replaceAll(RegExp(r'\s+'), '')}';

      try {
        final authPhoto = user.photoURL?.trim() ?? '';
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'displayName': displayName,
          'username': handle,
          'email': user.email ?? '',
          if (authPhoto.isNotEmpty) 'photoUrl': authPhoto,
          'gender': gender,
          'age': age,
          'weight': weight,
          'weightUnit': weightUnit,
          'height': height,
          'heightUnit': heightUnit,
          'goal': goal,
          'activityLevel': activityLevel,
          'profileCompleted': true,
          'completedWorkouts': FieldValue.increment(0),
          'steps': FieldValue.increment(0),
          'calories': FieldValue.increment(0),
          'progressPercent': 45,
          'points': FieldValue.increment(0),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        await _db.collection('leaderboard').doc(user.uid).set({
          'uid': user.uid,
          'displayName': displayName,
          'username': handle,
          if (authPhoto.isNotEmpty) 'photoUrl': authPhoto,
          'points': FieldValue.increment(0),
          'completedWorkouts': FieldValue.increment(0),
          'calories': FieldValue.increment(0),
          'progressPercent': 45,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('Error saving profile setup: $e');
      }
    }
    notifyListeners();
  }

  Future<void> updateProfile({
    required String username,
    required String email,
    required String gender,
    required String ageText,
    required String weightText,
    required String heightText,
  }) async {
    final cleanUsername = username.trim();
    final displayName =
        cleanUsername.startsWith('@') ? cleanUsername.substring(1) : cleanUsername;
    final parsedAge = int.tryParse(ageText.trim());
    final parsedWeight = _extractNumeric(weightText);
    final parsedWeightUnit = _extractUnit(weightText, fallback: weightUnit);
    final parsedHeight = _extractNumeric(heightText);
    final parsedHeightUnit = _extractUnit(heightText, fallback: heightUnit);

    this.gender = gender.trim().isNotEmpty ? gender.trim() : this.gender;
    if (parsedAge != null) age = parsedAge;
    if (parsedWeight != null) weight = parsedWeight;
    weightUnit = parsedWeightUnit;
    if (parsedHeight != null) height = parsedHeight;
    heightUnit = parsedHeightUnit;

    final user = _currentUser;
    if (user == null) {
      notifyListeners();
      return;
    }

    if (displayName.isNotEmpty) {
      try {
        await user.updateDisplayName(displayName);
      } catch (_) {}
    }

    final handle = cleanUsername.startsWith('@')
        ? cleanUsername
        : '@${cleanUsername.toLowerCase().replaceAll(RegExp(r'\s+'), '')}';

    final updateData = <String, dynamic>{
      'uid': user.uid,
      'username': handle,
      if (displayName.isNotEmpty) 'displayName': displayName,
      if (email.trim().isNotEmpty) 'email': email.trim(),
      if (gender.trim().isNotEmpty) 'gender': gender.trim(),
      if (parsedAge != null) 'age': parsedAge,
      if (parsedWeight != null) 'weight': parsedWeight,
      'weightUnit': parsedWeightUnit,
      if (parsedHeight != null) 'height': parsedHeight,
      'heightUnit': parsedHeightUnit,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _db
        .collection('users')
        .doc(user.uid)
        .set(updateData, SetOptions(merge: true));

    await _db.collection('leaderboard').doc(user.uid).set({
      'uid': user.uid,
      if (displayName.isNotEmpty) 'displayName': displayName,
      'username': handle,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    notifyListeners();
  }

  Future<void> updateGoal(String newGoal) async {
    goal = newGoal;
    final user = _currentUser;
    if (user != null) {
      await _db.collection('users').doc(user.uid).set({
        'goal': newGoal,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    notifyListeners();
  }

  /// Compresses/encodes a gallery-picked image and saves it to `users/{uid}.photoUrl`
  /// and `leaderboard/{uid}.photoUrl` so it persists across the entire app.
  /// Returns `(dataUrl, savedToCloud)`.
  Future<({String dataUrl, bool savedToCloud, String? cloudError})>
      updateProfilePhoto(Uint8List imageBytes) async {
    final dataUrl = 'data:image/jpeg;base64,${base64Encode(imageBytes)}';
    if (dataUrl.length > 240000) {
      throw Exception('Image is too large. Please choose a smaller picture.');
    }

    final user = _currentUser;
    final uid = user?.uid ?? 'guest';
    _cachedPhotoByUid[uid] = dataUrl;
    notifyListeners();

    if (user != null) {
      try {
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'photoUrl': dataUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        try {
          await _db.collection('leaderboard').doc(user.uid).set({
            'uid': user.uid,
            'photoUrl': dataUrl,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } catch (_) {}

        return (dataUrl: dataUrl, savedToCloud: true, cloudError: null);
      } catch (e) {
        return (
          dataUrl: dataUrl,
          savedToCloud: false,
          cloudError: e.toString(),
        );
      }
    }

    return (dataUrl: dataUrl, savedToCloud: false, cloudError: null);
  }

  Future<({String dataUrl, bool savedToCloud, String? cloudError})>
      updateCoverPhoto(Uint8List imageBytes) async {
    final dataUrl = 'data:image/jpeg;base64,${base64Encode(imageBytes)}';
    if (dataUrl.length > 240000) {
      throw Exception('Cover image is too large. Please choose a smaller picture.');
    }

    final user = _currentUser;
    final uid = user?.uid ?? 'guest';
    _cachedCoverByUid[uid] = dataUrl;
    notifyListeners();

    if (user != null) {
      try {
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'coverUrl': dataUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return (dataUrl: dataUrl, savedToCloud: true, cloudError: null);
      } catch (e) {
        return (
          dataUrl: dataUrl,
          savedToCloud: false,
          cloudError: e.toString(),
        );
      }
    }

    return (dataUrl: dataUrl, savedToCloud: false, cloudError: null);
  }

  Future<void> removeProfilePhoto() async {
    final user = _currentUser;
    final uid = user?.uid ?? 'guest';
    _cachedPhotoByUid.remove(uid);
    notifyListeners();

    if (user != null) {
      try {
        await _db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'photoUrl': '',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        await _db.collection('leaderboard').doc(user.uid).set({
          'uid': user.uid,
          'photoUrl': '',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  double? _extractNumeric(String raw) {
    final match = RegExp(r'[\d.]+').firstMatch(raw.trim());
    if (match == null) return null;
    return double.tryParse(match.group(0)!);
  }

  String _extractUnit(String raw, {required String fallback}) {
    final cleaned = raw.replaceAll(RegExp(r'[\d.\s]+'), '').trim();
    if (cleaned.isEmpty) return fallback;
    return cleaned.length > 10 ? cleaned.substring(0, 10) : cleaned;
  }
}
