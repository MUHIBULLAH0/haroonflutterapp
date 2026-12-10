import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../features/member/my_workouts/models/workout_model.dart';
import 'home_firestore_service.dart';
import 'notification_service.dart';

class WorkoutPlan {
  final String id;
  final String title;
  final String description;
  final String category;
  final String exercisesText;
  final String durationText;
  final int exerciseCount;
  final int durationMinutes;
  final String imagePath;
  final bool featured;
  final String sectionTitle;
  final int order;
  final List<WorkoutExercise> exercises;

  const WorkoutPlan({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.exercisesText,
    required this.durationText,
    required this.exerciseCount,
    required this.durationMinutes,
    required this.imagePath,
    this.featured = false,
    this.sectionTitle = 'Workouts',
    this.order = 0,
    required this.exercises,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'exercisesText': exercisesText,
      'durationText': durationText,
      'exerciseCount': exerciseCount,
      'durationMinutes': durationMinutes,
      'imageAsset': imagePath,
      'featured': featured,
      'sectionTitle': sectionTitle,
      'order': order,
      'exercises': exercises
          .map(
            (e) => {
              'id': e.id,
              'stepNumber': e.stepNumber,
              'totalSteps': e.totalSteps,
              'title': e.title,
              'description': e.description,
              'durationText': e.durationText,
              'totalDurationSeconds': e.totalDurationSeconds,
              'progress': e.progress,
              'imagePath': e.imagePath,
              'thumbnailPath': e.thumbnailPath,
            },
          )
          .toList(),
    };
  }

  factory WorkoutPlan.fromDoc(String id, Map<String, dynamic> data) {
    final rawExercises = data['exercises'] as List<dynamic>?;
    final parsedExercises = (rawExercises ?? const []).map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      return WorkoutExercise(
        id: (map['id'] as num?)?.toInt() ?? 1,
        stepNumber: (map['stepNumber'] as num?)?.toInt() ?? 1,
        totalSteps: (map['totalSteps'] as num?)?.toInt() ?? 12,
        title: (map['title'] as String?) ?? 'Exercise',
        description: (map['description'] as String?) ?? '',
        durationText: (map['durationText'] as String?) ?? '08 Mints',
        totalDurationSeconds:
            (map['totalDurationSeconds'] as num?)?.toInt() ?? 90,
        progress: (map['progress'] as num?)?.toDouble() ?? 0.0,
        imagePath: (map['imagePath'] as String?) ??
            'assets/images/workouts/tree_pose.png',
        thumbnailPath: (map['thumbnailPath'] as String?) ??
            'assets/images/workouts/tree_pose_thumb.png',
        textColor: Colors.black,
        subtitleColor: const Color(0xFF333333),
      );
    }).toList();

    final count = (data['exerciseCount'] as num?)?.toInt() ?? 12;
    final mins = (data['durationMinutes'] as num?)?.toInt() ?? 45;
    final cat = (data['category'] as String?) ?? 'HIIT';

    return WorkoutPlan(
      id: id,
      title: (data['title'] as String?) ?? 'Workout',
      description: (data['description'] as String?) ??
          WorkoutSessionData.sessionDescription,
      category: cat,
      exercisesText: (data['exercisesText'] as String?) ?? '$count Exercise',
      durationText: (data['durationText'] as String?) ?? '$mins Mints',
      exerciseCount: count,
      durationMinutes: mins,
      imagePath: (data['imageAsset'] as String?) ??
          (data['imagePath'] as String?) ??
          'assets/images/workouts/workout.png',
      featured: (data['featured'] as bool?) ?? false,
      sectionTitle: (data['sectionTitle'] as String?) ??
          (cat == 'Strength' ? 'Workout' : 'Workouts'),
      order: (data['order'] as num?)?.toInt() ?? 0,
      exercises: parsedExercises.isNotEmpty
          ? parsedExercises
          : (cat == 'Strength'
              ? WorkoutSessionData.getStrengthExercises()
              : WorkoutSessionData.getExercises()),
    );
  }
}

/// Firestore backend service for workout catalog, per-workout exercise progress,
/// and workout completion stats/leaderboard/notification updates.
class WorkoutService {
  WorkoutService._();

  static final WorkoutService instance = WorkoutService._();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  static List<WorkoutPlan> get defaultCatalog {
    final recoveryExercises = WorkoutSessionData.getExercises();
    final strengthExercises = WorkoutSessionData.getStrengthExercises();

    return [
      WorkoutPlan(
        id: 'flexibility_recovery',
        title: 'Flexibility + Recovery',
        description: WorkoutSessionData.sessionDescription,
        category: 'Yoga',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/workout.png',
        featured: true,
        order: 0,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'hiit_fat_burners',
        title: 'Fat Burners',
        description: WorkoutSessionData.sessionDescription,
        category: 'HIIT',
        exercisesText: '12 Exercise',
        durationText: '45 Mints',
        exerciseCount: 12,
        durationMinutes: 45,
        imagePath: 'assets/images/workouts/fat_burners.png',
        order: 1,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'hiit_blaze_burn',
        title: 'Blaze Burn',
        description: WorkoutSessionData.sessionDescription,
        category: 'HIIT',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/blaze_burn.png',
        order: 2,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'hiit_fire_up',
        title: 'Fire Up Fat Loss',
        description: WorkoutSessionData.sessionDescription,
        category: 'HIIT',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/fire_up_fat_loss.png',
        order: 3,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'yoga_flow_and_flex',
        title: 'Flow & Flex',
        description: WorkoutSessionData.sessionDescription,
        category: 'Yoga',
        exercisesText: '12 Exercise',
        durationText: '45 Mints',
        exerciseCount: 12,
        durationMinutes: 45,
        imagePath: 'assets/images/workouts/yoga_flow_and_flex.png',
        order: 4,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'yoga_zen_stretch',
        title: 'Zen Stretch',
        description: WorkoutSessionData.sessionDescription,
        category: 'Yoga',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/yoga_zen_stretch.png',
        order: 5,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'yoga_fusion',
        title: 'Yoga Fusion',
        description: WorkoutSessionData.sessionDescription,
        category: 'Yoga',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/yoga_fusion.png',
        order: 6,
        exercises: recoveryExercises,
      ),
      WorkoutPlan(
        id: 'strength_lower_body',
        title: 'Lower Body Workout',
        description: WorkoutSessionData.strengthDescription,
        category: 'Strength',
        exercisesText: '12 Exercise',
        durationText: '34 Mints',
        exerciseCount: 12,
        durationMinutes: 34,
        imagePath: 'assets/images/workouts/strength_squat.png',
        sectionTitle: 'Workout',
        order: 7,
        exercises: strengthExercises,
      ),
      WorkoutPlan(
        id: 'strength_blaze_burn',
        title: 'Blaze Burn',
        description: WorkoutSessionData.strengthDescription,
        category: 'Strength',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/strength_cable.png',
        sectionTitle: 'Workout',
        order: 8,
        exercises: strengthExercises,
      ),
      WorkoutPlan(
        id: 'strength_fire_up',
        title: 'Fire Up Fat Loss',
        description: WorkoutSessionData.strengthDescription,
        category: 'Strength',
        exercisesText: '12 Exercise',
        durationText: '58 Mints',
        exerciseCount: 12,
        durationMinutes: 58,
        imagePath: 'assets/images/workouts/strength_crossover.png',
        sectionTitle: 'Workout',
        order: 9,
        exercises: strengthExercises,
      ),
    ];
  }

  /// Ensures default workout catalog exists in Firestore `workouts` collection.
  Future<void> ensureWorkoutsSeeded() async {
    final user = _currentUser;
    if (user == null) return;

    try {
      final col = _db.collection('workouts');
      final snap = await col.limit(1).get();
      if (snap.docs.isNotEmpty) return;

      final batch = _db.batch();
      for (final workout in defaultCatalog) {
        batch.set(col.doc(workout.id), workout.toFirestore());
      }
      await batch.commit();
    } catch (_) {}
  }

  /// Streams all catalog workouts (excluding the home-only featured banner if desired
  /// or returning all non-featured category workouts for AllWorkoutsScreen).
  Stream<List<WorkoutPlan>> watchAllWorkouts({bool includeFeatured = false}) {
    final fallback = includeFeatured
        ? defaultCatalog
        : defaultCatalog.where((w) => !w.featured).toList();

    if (!_isFirebaseReady || _currentUser == null) {
      return Stream.value(fallback);
    }

    return _db
        .collection('workouts')
        .orderBy('order')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return fallback;
      final list = snap.docs
          .map((doc) => WorkoutPlan.fromDoc(doc.id, doc.data()))
          .where((w) => includeFeatured || !w.featured)
          .toList();
      return list.isEmpty ? fallback : list;
    });
  }

  /// Streams user progress for a specific workout (`users/{uid}/workout_progress/{workoutId}`).
  /// Returns map of exerciseId (as String) -> progress (0.0 .. 1.0).
  Stream<Map<String, double>> watchWorkoutProgress(String workoutId) {
    final user = _currentUser;
    if (user == null || workoutId.isEmpty) {
      return Stream.value(const {});
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('workout_progress')
        .doc(workoutId)
        .snapshots()
        .map((snap) {
      final data = snap.data();
      final rawMap = data?['exerciseProgress'] as Map<String, dynamic>?;
      if (rawMap == null) return const {};
      return rawMap.map(
        (key, value) => MapEntry(key, (value as num).toDouble().clamp(0.0, 1.0)),
      );
    });
  }

  /// Marks an individual exercise's progress (e.g. 1.0 when finished or skipped past).
  Future<void> updateExerciseProgress({
    required String workoutId,
    required int exerciseId,
    required double progress,
  }) async {
    final user = _currentUser;
    if (user == null || workoutId.isEmpty) return;

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('workout_progress')
          .doc(workoutId)
          .set({
        'workoutId': workoutId,
        'exerciseProgress': {'$exerciseId': progress.clamp(0.0, 1.0)},
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// Records a completed workout session across:
  /// - `users/{uid}` (completedWorkouts, calories, steps, points, progressPercent)
  /// - `users/{uid}/daily_stats/{todayKey}`
  /// - `users/{uid}/workout_progress/{workoutId}`
  /// - `leaderboard/{uid}`
  /// - `users/{uid}/notifications`
  Future<void> completeWorkoutSession({
    String? workoutId,
    String? workoutTitle,
    List<int> exerciseIds = const [],
    int caloriesBurned = 220,
    int stepsAdded = 1200,
    int pointsEarned = 30,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final todayKey = HomeFirestoreService.formatDateKey(DateTime.now());
    final userRef = _db.collection('users').doc(user.uid);
    final dailyRef = userRef.collection('daily_stats').doc(todayKey);

    try {
      final userSnap = await userRef.get();
      final userData = userSnap.data() ?? const <String, dynamic>{};
      final currentProgress =
          (userData['progressPercent'] as num?)?.toInt() ?? 45;
      final nextProgress = (currentProgress + 5).clamp(0, 100);
      final displayName = (userData['displayName'] as String?)?.trim() ??
          (user.displayName?.trim() ?? '');
      final rawName =
          (userData['username'] as String?)?.trim() ??
              (displayName.isNotEmpty
                  ? '@${displayName.toLowerCase().replaceAll(RegExp(r'\s+'), '')}'
                  : '@member');
      final photoUrl = ((userData['photoUrl'] as String?) ??
              (userData['photoURL'] as String?) ??
              user.photoURL ??
              '')
          .trim();

      final batch = _db.batch();

      batch.set(
        userRef,
        {
          'uid': user.uid,
          'completedWorkouts': FieldValue.increment(1),
          'calories': FieldValue.increment(caloriesBurned),
          'steps': FieldValue.increment(stepsAdded),
          'points': FieldValue.increment(pointsEarned),
          'progressPercent': nextProgress,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        dailyRef,
        {
          'date': todayKey,
          'completedWorkouts': FieldValue.increment(1),
          'calories': FieldValue.increment(caloriesBurned),
          'steps': FieldValue.increment(stepsAdded),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      if (workoutId != null && workoutId.isNotEmpty) {
        final progressMap = <String, double>{
          for (final id in exerciseIds) '$id': 1.0,
        };
        batch.set(
          userRef.collection('workout_progress').doc(workoutId),
          {
            'workoutId': workoutId,
            'completed': true,
            'completedCount': FieldValue.increment(1),
            if (progressMap.isNotEmpty) 'exerciseProgress': progressMap,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      }

      batch.set(
        _db.collection('leaderboard').doc(user.uid),
        {
          'uid': user.uid,
          if (displayName.isNotEmpty) 'displayName': displayName,
          'username': rawName,
          if (photoUrl.isNotEmpty) 'photoUrl': photoUrl,
          'points': FieldValue.increment(pointsEarned),
          'completedWorkouts': FieldValue.increment(1),
          'steps': FieldValue.increment(stepsAdded),
          'calories': FieldValue.increment(caloriesBurned),
          'progressPercent': nextProgress,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await batch.commit();

      final label = (workoutTitle != null && workoutTitle.isNotEmpty)
          ? workoutTitle
          : 'your workout';
      await NotificationService.instance.addNotification(
        prefix: 'Workout Completed!',
        message:
            'You finished $label and earned +$pointsEarned points ($caloriesBurned Kcal burned).',
        type: 'workout',
      );
    } catch (e) {
      debugPrint('Error recording workout completion: $e');
    }
  }
}
