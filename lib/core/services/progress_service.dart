import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'home_firestore_service.dart';

class DailyProgressPoint {
  final String dateKey;
  final String dayNumber;
  final String dayName;
  final double ratio; // 0.0 .. 1.0

  const DailyProgressPoint({
    required this.dateKey,
    required this.dayNumber,
    required this.dayName,
    required this.ratio,
  });

  String get chartLabel => '$dayNumber\n$dayName';
}

class ProgressSummaryData {
  final int completedWorkouts;
  final int steps;
  final int calories;
  final int progressPercent;
  final List<DailyProgressPoint> weeklyPoints;

  const ProgressSummaryData({
    required this.completedWorkouts,
    required this.steps,
    required this.calories,
    required this.progressPercent,
    required this.weeklyPoints,
  });

  String get formattedSteps {
    if (steps >= 1000) {
      final k = (steps / 1000).toStringAsFixed(1);
      return k.endsWith('.0') ? '${k.substring(0, k.length - 2)}k' : '${k}k';
    }
    return '$steps';
  }

  String get formattedCalories => '$calories Kcal';

  static ProgressSummaryData fallback() {
    final now = DateTime.now();
    const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const sampleRatios = [0.15, 0.70, 0.25, 0.62, 0.30, 0.78, 0.88];

    final points = List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      return DailyProgressPoint(
        dateKey: HomeFirestoreService.formatDateKey(day),
        dayNumber: day.day.toString().padLeft(2, '0'),
        dayName: dayNames[day.weekday - 1],
        ratio: sampleRatios[index],
      );
    });

    return ProgressSummaryData(
      completedWorkouts: 24,
      steps: 12900,
      calories: 789,
      progressPercent: 88,
      weeklyPoints: points,
    );
  }
}

/// Firestore backend service for ProgressScreen:
/// combines totals from `users/{uid}` and 7-day history from
/// `users/{uid}/daily_stats/{dateKey}`.
class ProgressService {
  ProgressService._();

  static final ProgressService instance = ProgressService._();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<ProgressSummaryData> watchProgressSummary() {
    final user = _currentUser;
    if (user == null) {
      return Stream.value(ProgressSummaryData.fallback());
    }

    final userRef = _db.collection('users').doc(user.uid);
    return userRef.snapshots().asyncMap((userSnap) async {
      final userData = userSnap.data() ?? const <String, dynamic>{};
      final now = DateTime.now();
      const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

      final dateKeys = List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        return HomeFirestoreService.formatDateKey(d);
      });

      final dailyDocs = <String, Map<String, dynamic>>{};
      try {
        final statsSnap = await userRef
            .collection('daily_stats')
            .where('date', whereIn: dateKeys)
            .get();
        for (final doc in statsSnap.docs) {
          dailyDocs[doc.id] = doc.data();
        }
      } catch (_) {}

      final points = List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        final key = dateKeys[i];
        final data = dailyDocs[key];
        final workouts = (data?['completedWorkouts'] as num?)?.toInt() ?? 0;
        final cals = (data?['calories'] as num?)?.toInt() ?? 0;
        final steps = (data?['steps'] as num?)?.toInt() ?? 0;

        // Score activity ratio cleanly from daily stats (0.05 baseline .. 1.0 max)
        final rawScore =
            (workouts * 0.35) + (cals / 600.0) * 0.4 + (steps / 8000.0) * 0.25;
        final ratio = rawScore > 0 ? rawScore.clamp(0.12, 0.96) : 0.08;

        return DailyProgressPoint(
          dateKey: key,
          dayNumber: d.day.toString().padLeft(2, '0'),
          dayName: dayNames[d.weekday - 1],
          ratio: ratio,
        );
      });

      return ProgressSummaryData(
        completedWorkouts:
            (userData['completedWorkouts'] as num?)?.toInt() ?? 0,
        steps: (userData['steps'] as num?)?.toInt() ?? 0,
        calories: (userData['calories'] as num?)?.toInt() ?? 0,
        progressPercent:
            ((userData['progressPercent'] as num?)?.toInt() ?? 45).clamp(0, 100),
        weeklyPoints: points,
      );
    });
  }
}
