import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Stores the current user's profile setup details and completion state.
class UserProfileService extends ChangeNotifier {
  UserProfileService._();

  static final UserProfileService instance = UserProfileService._();

  final Set<String> _completedUids = <String>{};

  String? gender;
  int? age;
  double? weight;
  String weightUnit = 'Kg';
  double? height;
  String heightUnit = 'Cm';
  String goal = 'Gain Weight';
  String? activityLevel;

  bool isCompletedForCurrentUser() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    return _completedUids.contains(uid);
  }

  void saveProfileSetup({
    required String gender,
    required int age,
    required double weight,
    required String weightUnit,
    required double height,
    required String heightUnit,
    required String goal,
    required String activityLevel,
  }) {
    this.gender = gender;
    this.age = age;
    this.weight = weight;
    this.weightUnit = weightUnit;
    this.height = height;
    this.heightUnit = heightUnit;
    this.goal = goal;
    this.activityLevel = activityLevel;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _completedUids.add(uid);
    }
    notifyListeners();
  }
}
