import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../features/member/my_workouts/models/workout_model.dart';
import 'community_service.dart';
import 'notification_service.dart';
import 'workout_service.dart';

class HomeUserData {
  final String displayName;
  final int progressPercent;
  final String? photoUrl;

  const HomeUserData({
    required this.displayName,
    required this.progressPercent,
    this.photoUrl,
  });
}

class DailyStatsData {
  final int completedWorkouts;
  final int steps;
  final int calories;

  const DailyStatsData({
    required this.completedWorkouts,
    required this.steps,
    required this.calories,
  });

  String get formattedSteps {
    if (steps >= 1000) {
      final k = (steps / 1000).toStringAsFixed(1);
      return k.endsWith('.0') ? '${k.substring(0, k.length - 2)}k' : '${k}k';
    }
    return '$steps';
  }

  String get formattedCalories => '$calories Kcal';
}

class FeaturedWorkoutData {
  final String id;
  final String title;
  final String description;
  final int exerciseCount;
  final int durationMinutes;
  final String imageAsset;
  final List<WorkoutExercise>? exercises;

  const FeaturedWorkoutData({
    this.id = 'flexibility_recovery',
    required this.title,
    this.description = WorkoutSessionData.sessionDescription,
    required this.exerciseCount,
    required this.durationMinutes,
    required this.imageAsset,
    this.exercises,
  });
}

/// Firestore backend service for HomeScreen data (user header, daily stats,
/// featured workout, and progress summary).
class HomeFirestoreService {
  HomeFirestoreService._();

  static final HomeFirestoreService instance = HomeFirestoreService._();

  static const FeaturedWorkoutData defaultWorkout = FeaturedWorkoutData(
    title: 'Flexibility +\nRecovery',
    exerciseCount: 12,
    durationMinutes: 58,
    imageAsset: 'assets/images/workouts/workout.png',
  );

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  static String formatDateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Ensures the signed-in user has a profile document and today's stats
  /// document in Firestore so HomeScreen always has live documents to stream.
  Future<void> ensureHomeDataInitialized() async {
    final user = _currentUser;
    if (user == null) return;

    final userRef = _db.collection('users').doc(user.uid);
    final userSnap = await userRef.get();
    final authPhoto = user.photoURL?.trim() ?? '';
    if (!userSnap.exists) {
      await userRef.set({
        'uid': user.uid,
        'displayName': user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : 'Member',
        'email': user.email ?? '',
        if (authPhoto.isNotEmpty) 'photoUrl': authPhoto,
        'progressPercent': 45,
        'completedWorkouts': 0,
        'steps': 0,
        'calories': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } else if (authPhoto.isNotEmpty) {
      final existingPhoto = (userSnap.data()?['photoUrl'] as String?)?.trim() ?? '';
      if (existingPhoto.isEmpty) {
        await userRef.set({
          'photoUrl': authPhoto,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }

    final todayKey = formatDateKey(DateTime.now());
    final todayRef = userRef.collection('daily_stats').doc(todayKey);
    final todaySnap = await todayRef.get();
    if (!todaySnap.exists) {
      await todayRef.set({
        'date': todayKey,
        'completedWorkouts': 0,
        'steps': 0,
        'calories': 0,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    // Seed catalog, community leaderboard/challenges, and default notifications
    await Future.wait([
      WorkoutService.instance.ensureWorkoutsSeeded(),
      CommunityService.instance.ensureCommunitySeeded(),
      NotificationService.instance.ensureDefaultNotifications(),
    ]);
  }

  Stream<HomeUserData> watchUserSummary() {
    final user = _currentUser;
    final fallbackName = (user?.displayName?.trim().isNotEmpty == true)
        ? user!.displayName!.trim()
        : 'Ali Khan';
    final authPhoto = user?.photoURL?.trim();

    if (!_isFirebaseReady || user == null) {
      return Stream.value(
        HomeUserData(
          displayName: fallbackName,
          progressPercent: 45,
          photoUrl: authPhoto,
        ),
      );
    }

    return _db.collection('users').doc(user.uid).snapshots().map((snap) {
      final data = snap.data();
      final name = (data?['displayName'] as String?)?.trim();
      final progress = (data?['progressPercent'] as num?)?.toInt() ?? 45;
      final storedPhoto =
          ((data?['photoUrl'] as String?) ?? (data?['photoURL'] as String?))
              ?.trim();
      final effectivePhoto =
          (storedPhoto != null && storedPhoto.isNotEmpty) ? storedPhoto : authPhoto;

      return HomeUserData(
        displayName: (name != null && name.isNotEmpty) ? name : fallbackName,
        progressPercent: progress.clamp(0, 100),
        photoUrl: effectivePhoto,
      );
    });
  }

  Stream<DailyStatsData> watchDailyStats(String dateKey) {
    final user = _currentUser;
    if (!_isFirebaseReady || user == null) {
      return Stream.value(
        const DailyStatsData(completedWorkouts: 0, steps: 0, calories: 0),
      );
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('daily_stats')
        .doc(dateKey)
        .snapshots()
        .map((snap) {
          final data = snap.data();
          if (data == null) {
            return const DailyStatsData(
              completedWorkouts: 0,
              steps: 0,
              calories: 0,
            );
          }
          return DailyStatsData(
            completedWorkouts:
                (data['completedWorkouts'] as num?)?.toInt() ?? 0,
            steps: (data['steps'] as num?)?.toInt() ?? 0,
            calories: (data['calories'] as num?)?.toInt() ?? 0,
          );
        });
  }

  Stream<FeaturedWorkoutData> watchFeaturedWorkout() {
    final user = _currentUser;
    if (!_isFirebaseReady || user == null) {
      return Stream.value(defaultWorkout);
    }

    return _db
        .collection('workouts')
        .where('featured', isEqualTo: true)
        .limit(1)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return defaultWorkout;
          final doc = snap.docs.first;
          final plan = WorkoutPlan.fromDoc(doc.id, doc.data());
          return FeaturedWorkoutData(
            id: plan.id,
            title: plan.title,
            description: plan.description,
            exerciseCount: plan.exerciseCount,
            durationMinutes: plan.durationMinutes,
            imageAsset: plan.imagePath,
            exercises: plan.exercises,
          );
        });
  }
}
