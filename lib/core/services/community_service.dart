import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../../features/member/my_workouts/models/workout_model.dart';
import 'home_firestore_service.dart';
import 'notification_service.dart';

class LeaderboardEntry {
  final String uid;
  final int rankNumber;
  final String displayName;
  final String username;
  final String? photoUrl;
  final int points;
  final int completedWorkouts;
  final int steps;
  final int calories;
  final int progressPercent;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.uid,
    required this.rankNumber,
    this.displayName = '',
    required this.username,
    this.photoUrl,
    required this.points,
    this.completedWorkouts = 0,
    this.steps = 0,
    this.calories = 0,
    this.progressPercent = 0,
    this.isCurrentUser = false,
  });

  String get displayLabel {
    final name = displayName.trim();
    if (name.isNotEmpty) return name;
    return username;
  }

  String get rankLabel {
    final mod100 = rankNumber % 100;
    if (mod100 >= 11 && mod100 <= 13) return '${rankNumber}th';
    switch (rankNumber % 10) {
      case 1:
        return '${rankNumber}st';
      case 2:
        return '${rankNumber}nd';
      case 3:
        return '${rankNumber}rd';
      default:
        return '${rankNumber}th';
    }
  }

  String get pointsLabel => '$points Points';
}

class LeaderboardSnapshot {
  final List<LeaderboardEntry> entries;
  final int currentUserScore;
  final String currentUserRank;
  final bool needsRulesDeploy;

  const LeaderboardSnapshot({
    required this.entries,
    required this.currentUserScore,
    required this.currentUserRank,
    this.needsRulesDeploy = false,
  });

  static LeaderboardSnapshot fallback() {
    return const LeaderboardSnapshot(
      currentUserScore: 220,
      currentUserRank: '27th',
      entries: [
        LeaderboardEntry(
          uid: 'seed_1',
          rankNumber: 1,
          username: '@alikhan',
          points: 400,
        ),
        LeaderboardEntry(
          uid: 'seed_2',
          rankNumber: 2,
          username: '@Username',
          points: 390,
        ),
        LeaderboardEntry(
          uid: 'seed_3',
          rankNumber: 3,
          username: '@Username',
          points: 370,
        ),
        LeaderboardEntry(
          uid: 'seed_4',
          rankNumber: 4,
          username: '@username',
          points: 360,
        ),
        LeaderboardEntry(
          uid: 'seed_5',
          rankNumber: 5,
          username: '@username',
          points: 320,
        ),
        LeaderboardEntry(
          uid: 'seed_6',
          rankNumber: 6,
          username: '@username',
          points: 320,
        ),
        LeaderboardEntry(
          uid: 'seed_7',
          rankNumber: 7,
          username: '@username',
          points: 310,
        ),
      ],
    );
  }
}

class ChallengeDayItem {
  final int dayNumber;
  final String title;
  final String duration;
  final double defaultProgress;

  const ChallengeDayItem({
    required this.dayNumber,
    required this.title,
    required this.duration,
    this.defaultProgress = 0.0,
  });
}

class ChallengeItem {
  final String id;
  final String title;
  final String cardTitle;
  final String description;
  final String duration;
  final String minutes;
  final String totalPointsText;
  final int pointsPerDay;
  final String imagePath;
  final List<ChallengeDayItem> days;
  final List<WorkoutExercise> exercises;

  const ChallengeItem({
    required this.id,
    required this.title,
    required this.cardTitle,
    required this.description,
    required this.duration,
    required this.minutes,
    required this.totalPointsText,
    required this.pointsPerDay,
    required this.imagePath,
    required this.days,
    required this.exercises,
  });
}

/// Firestore backend service for CommunityScreen & ChallengeDetailScreen:
/// - `leaderboard/{uid}`
/// - `challenges/{challengeId}`
/// - `users/{uid}/challenge_progress/{challengeId}`
class CommunityService {
  CommunityService._();

  static final CommunityService instance = CommunityService._();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  static const List<WorkoutExercise> defaultChallengeExercises = [
    WorkoutExercise(
      id: 1,
      stepNumber: 1,
      title: 'Global Squat',
      description: 'Builds leg and core strength with a held weight',
      imagePath: 'assets/images/workouts/squat_challenge.jpg',
      thumbnailPath: 'assets/images/workouts/squat_challenge.jpg',
      textColor: Colors.black,
      subtitleColor: Color(0xFF1A1A1A),
    ),
    WorkoutExercise(
      id: 2,
      stepNumber: 2,
      title: 'Pulse Squat',
      description: 'Keeps tension in quads and glutes for deeper endurance',
      imagePath: 'assets/images/workouts/squat_challenge.jpg',
      thumbnailPath: 'assets/images/workouts/squat_challenge.jpg',
      textColor: Colors.black,
      subtitleColor: Color(0xFF1A1A1A),
    ),
    WorkoutExercise(
      id: 3,
      stepNumber: 3,
      title: 'Jump Squat',
      description: 'Builds explosive lower-body power and stamina',
      imagePath: 'assets/images/workouts/squat_challenge.jpg',
      thumbnailPath: 'assets/images/workouts/squat_challenge.jpg',
      textColor: Colors.black,
      subtitleColor: Color(0xFF1A1A1A),
    ),
  ];

  static final List<ChallengeItem> defaultChallenges = [
    const ChallengeItem(
      id: 'squat_100_a_day',
      title: 'Squat 100 a Day',
      cardTitle: 'Squat 100\na Day',
      description:
          'Take on the Squat 100 challenge and boost your lower body power. '
          'Commit to 100 squats every day for 2 weeks to build strength, '
          'improve endurance, and feel the burn!',
      duration: '2 weeks',
      minutes: '28 Mints',
      totalPointsText: '400 Points',
      pointsPerDay: 40,
      imagePath: 'assets/images/workouts/squat_challenge.jpg',
      days: [
        ChallengeDayItem(
          dayNumber: 1,
          title: 'Day 01',
          duration: '28 Mints',
          defaultProgress: 1.0,
        ),
        ChallengeDayItem(
          dayNumber: 2,
          title: 'Day 02',
          duration: '28 Mints',
          defaultProgress: 1.0,
        ),
        ChallengeDayItem(
          dayNumber: 3,
          title: 'Day 03',
          duration: '28 Mints',
          defaultProgress: 0.06,
        ),
      ],
      exercises: defaultChallengeExercises,
    ),
    const ChallengeItem(
      id: 'core_plank_challenge',
      title: 'Core Power Challenge',
      cardTitle: 'Core Power\nChallenge',
      description:
          'Strengthen your abs, obliques, and lower back with focused daily '
          'core sessions over 2 weeks for better posture and stability.',
      duration: '2 weeks',
      minutes: '25 Mints',
      totalPointsText: '350 Points',
      pointsPerDay: 40,
      imagePath: 'assets/images/workouts/squat_challenge.jpg',
      days: [
        ChallengeDayItem(dayNumber: 1, title: 'Day 01', duration: '25 Mints'),
        ChallengeDayItem(dayNumber: 2, title: 'Day 02', duration: '25 Mints'),
        ChallengeDayItem(dayNumber: 3, title: 'Day 03', duration: '25 Mints'),
      ],
      exercises: defaultChallengeExercises,
    ),
    const ChallengeItem(
      id: 'full_body_burn',
      title: 'Full Body Burn',
      cardTitle: 'Full Body\nBurn',
      description:
          'High-energy daily workouts designed to boost stamina, torch '
          'calories, and keep your streak alive.',
      duration: '2 weeks',
      minutes: '30 Mints',
      totalPointsText: '450 Points',
      pointsPerDay: 40,
      imagePath: 'assets/images/workouts/squat_challenge.jpg',
      days: [
        ChallengeDayItem(dayNumber: 1, title: 'Day 01', duration: '30 Mints'),
        ChallengeDayItem(dayNumber: 2, title: 'Day 02', duration: '30 Mints'),
        ChallengeDayItem(dayNumber: 3, title: 'Day 03', duration: '30 Mints'),
      ],
      exercises: defaultChallengeExercises,
    ),
  ];

  Future<void> ensureCommunitySeeded() async {
    final user = _currentUser;
    if (user == null) return;

    try {
      final lbCol = _db.collection('leaderboard');

      // Remove any legacy fake seed_* entries so only real Firebase users appear
      final existingDocs = await lbCol.get();
      final seedDocs = existingDocs.docs.where((d) => d.id.startsWith('seed_'));
      if (seedDocs.isNotEmpty) {
        final cleanupBatch = _db.batch();
        for (final doc in seedDocs) {
          cleanupBatch.delete(doc.reference);
        }
        await cleanupBatch.commit();
      }

      // Sync current user's real profile & performance into leaderboard/{uid}
      final userSnap = await _db.collection('users').doc(user.uid).get();
      final userData = userSnap.data() ?? const <String, dynamic>{};

      final rawDisplay = (userData['displayName'] as String?)?.trim().isNotEmpty == true
          ? (userData['displayName'] as String).trim()
          : (user.displayName?.trim() ?? '');
      final emailPrefix = (user.email?.split('@').first ?? '').trim();
      final resolvedName = rawDisplay.isNotEmpty
          ? rawDisplay
          : (emailPrefix.isNotEmpty ? emailPrefix : 'Member');

      final rawUsername = (userData['username'] as String?)?.trim();
      final handle = (rawUsername != null && rawUsername.isNotEmpty)
          ? rawUsername
          : '@${resolvedName.toLowerCase().replaceAll(RegExp(r'\s+'), '')}';

      final storedPhoto = ((userData['photoUrl'] as String?) ??
              (userData['photoURL'] as String?))
          ?.trim();
      final effectivePhoto = (storedPhoto != null && storedPhoto.isNotEmpty)
          ? storedPhoto
          : (user.photoURL?.trim() ?? '');

      final completedWorkouts =
          (userData['completedWorkouts'] as num?)?.toInt() ?? 0;
      final steps = (userData['steps'] as num?)?.toInt() ?? 0;
      final calories = (userData['calories'] as num?)?.toInt() ?? 0;
      final progressPercent =
          ((userData['progressPercent'] as num?)?.toInt() ?? 0).clamp(0, 100);
      final storedPoints = (userData['points'] as num?)?.toInt() ?? 0;
      final effectivePoints =
          storedPoints > 0 ? storedPoints : (completedWorkouts * 30);

      await lbCol.doc(user.uid).set({
        'uid': user.uid,
        'displayName': resolvedName,
        'username': handle,
        if (effectivePhoto.isNotEmpty) 'photoUrl': effectivePhoto,
        'points': effectivePoints,
        'completedWorkouts': completedWorkouts,
        'steps': steps,
        'calories': calories,
        'progressPercent': progressPercent,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final chCol = _db.collection('challenges');
      final chSnap = await chCol.limit(1).get();
      if (chSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (int i = 0; i < defaultChallenges.length; i++) {
          final ch = defaultChallenges[i];
          batch.set(chCol.doc(ch.id), {
            'title': ch.title,
            'cardTitle': ch.cardTitle,
            'description': ch.description,
            'duration': ch.duration,
            'minutes': ch.minutes,
            'totalPointsText': ch.totalPointsText,
            'pointsPerDay': ch.pointsPerDay,
            'imageAsset': ch.imagePath,
            'order': i,
            'days': ch.days
                .map((d) => {
                      'dayNumber': d.dayNumber,
                      'title': d.title,
                      'duration': d.duration,
                    })
                .toList(),
          });
        }
        await batch.commit();
      }
    } catch (_) {}
  }

  LeaderboardSnapshot _buildSnapshotFromMap(
    Map<String, Map<String, dynamic>> merged,
    User user, {
    bool needsRulesDeploy = false,
  }) {
    if (merged.isEmpty) {
      return LeaderboardSnapshot(
        entries: const [],
        currentUserScore: 0,
        currentUserRank: '--',
        needsRulesDeploy: needsRulesDeploy,
      );
    }

    final rows = merged.entries.toList()
      ..sort((a, b) {
        final da = a.value;
        final db = b.value;
        final wa = (da['completedWorkouts'] as num?)?.toInt() ?? 0;
        final wb = (db['completedWorkouts'] as num?)?.toInt() ?? 0;
        final paRaw = (da['points'] as num?)?.toInt() ?? 0;
        final pbRaw = (db['points'] as num?)?.toInt() ?? 0;
        final pa = paRaw > 0 ? paRaw : (wa * 30);
        final pb = pbRaw > 0 ? pbRaw : (wb * 30);
        if (pb != pa) return pb.compareTo(pa);
        if (wb != wa) return wb.compareTo(wa);

        final ca = (da['calories'] as num?)?.toInt() ?? 0;
        final cb = (db['calories'] as num?)?.toInt() ?? 0;
        if (cb != ca) return cb.compareTo(ca);

        final sa = (da['steps'] as num?)?.toInt() ?? 0;
        final sb = (db['steps'] as num?)?.toInt() ?? 0;
        if (sb != sa) return sb.compareTo(sa);

        final pra = (da['progressPercent'] as num?)?.toInt() ?? 0;
        final prb = (db['progressPercent'] as num?)?.toInt() ?? 0;
        return prb.compareTo(pra);
      });

    final entries = <LeaderboardEntry>[];
    int myScore = 0;
    String myRank = '--';

    for (int i = 0; i < rows.length; i++) {
      final uid = rows[i].key;
      final data = rows[i].value;
      final isMe = uid == user.uid;

      final completedWorkouts =
          (data['completedWorkouts'] as num?)?.toInt() ?? 0;
      final steps = (data['steps'] as num?)?.toInt() ?? 0;
      final calories = (data['calories'] as num?)?.toInt() ?? 0;
      final progressPercent =
          ((data['progressPercent'] as num?)?.toInt() ?? 0).clamp(0, 100);
      final rawPoints = (data['points'] as num?)?.toInt() ?? 0;
      final points = rawPoints > 0 ? rawPoints : (completedWorkouts * 30);

      final rawDisplay = (data['displayName'] as String?)?.trim() ?? '';
      final rawEmail = (data['email'] as String?)?.trim() ?? '';
      final emailPrefix =
          rawEmail.contains('@') ? rawEmail.split('@').first.trim() : '';
      final displayName = rawDisplay.isNotEmpty
          ? rawDisplay
          : (emailPrefix.isNotEmpty
              ? emailPrefix
              : (isMe && (user.displayName?.trim().isNotEmpty == true)
                  ? user.displayName!.trim()
                  : ''));

      final rawUsername = (data['username'] as String?)?.trim() ?? '';
      final username = rawUsername.isNotEmpty
          ? rawUsername
          : (displayName.isNotEmpty
              ? '@${displayName.toLowerCase().replaceAll(RegExp(r'\s+'), '')}'
              : '@member');

      final storedPhoto =
          ((data['photoUrl'] as String?) ?? (data['photoURL'] as String?))
              ?.trim();
      final photoUrl = (storedPhoto != null && storedPhoto.isNotEmpty)
          ? storedPhoto
          : (isMe ? user.photoURL?.trim() : null);

      final entry = LeaderboardEntry(
        uid: uid,
        rankNumber: i + 1,
        displayName: displayName,
        username: username,
        photoUrl: photoUrl,
        points: points,
        completedWorkouts: completedWorkouts,
        steps: steps,
        calories: calories,
        progressPercent: progressPercent,
        isCurrentUser: isMe,
      );
      entries.add(entry);

      if (isMe) {
        myScore = points;
        myRank = entry.rankLabel;
      }
    }

    return LeaderboardSnapshot(
      entries: entries,
      currentUserScore: myScore,
      currentUserRank: myRank,
      needsRulesDeploy: needsRulesDeploy,
    );
  }

  Stream<LeaderboardSnapshot> watchLeaderboard() async* {
    final user = _currentUser;
    if (user == null) {
      yield LeaderboardSnapshot.fallback();
      return;
    }

    try {
      await for (final usersSnap in _db.collection('users').snapshots()) {
        final merged = <String, Map<String, dynamic>>{};
        for (final doc in usersSnap.docs) {
          if (doc.id.startsWith('seed_')) continue;
          merged[doc.id] = Map<String, dynamic>.from(doc.data());
        }

        try {
          final lbSnap = await _db.collection('leaderboard').get();
          for (final doc in lbSnap.docs) {
            if (doc.id.startsWith('seed_')) continue;
            final lbData = doc.data();
            final existing = merged[doc.id];
            if (existing == null) {
              merged[doc.id] = Map<String, dynamic>.from(lbData);
            } else {
              final lbPoints = (lbData['points'] as num?)?.toInt() ?? 0;
              final uPoints = (existing['points'] as num?)?.toInt() ?? 0;
              if (lbPoints > uPoints) existing['points'] = lbPoints;

              final lbWorkouts =
                  (lbData['completedWorkouts'] as num?)?.toInt() ?? 0;
              final uWorkouts =
                  (existing['completedWorkouts'] as num?)?.toInt() ?? 0;
              if (lbWorkouts > uWorkouts) {
                existing['completedWorkouts'] = lbWorkouts;
              }

              final lbPhoto = (lbData['photoUrl'] as String?)?.trim() ?? '';
              final uPhoto = ((existing['photoUrl'] as String?) ??
                      (existing['photoURL'] as String?) ??
                      '')
                  .trim();
              if (uPhoto.isEmpty && lbPhoto.isNotEmpty) {
                existing['photoUrl'] = lbPhoto;
              }

              final lbName = (lbData['displayName'] as String?)?.trim() ?? '';
              final uName =
                  (existing['displayName'] as String?)?.trim() ?? '';
              if (uName.isEmpty && lbName.isNotEmpty) {
                existing['displayName'] = lbName;
              }
            }
          }
        } catch (_) {}

        yield _buildSnapshotFromMap(merged, user);
      }
    } catch (_) {
      // Fallback if `users` collection list is blocked by un-deployed rules:
      // try `leaderboard`, or at minimum the signed-in user's own profile doc.
      try {
        await for (final lbSnap in _db.collection('leaderboard').snapshots()) {
          final merged = <String, Map<String, dynamic>>{};
          for (final doc in lbSnap.docs) {
            if (doc.id.startsWith('seed_')) continue;
            merged[doc.id] = Map<String, dynamic>.from(doc.data());
          }
          yield _buildSnapshotFromMap(merged, user, needsRulesDeploy: true);
        }
      } catch (_) {
        await for (final mySnap
            in _db.collection('users').doc(user.uid).snapshots()) {
          final merged = <String, Map<String, dynamic>>{};
          if (mySnap.exists && mySnap.data() != null) {
            merged[user.uid] = Map<String, dynamic>.from(mySnap.data()!);
          } else {
            merged[user.uid] = {
              'uid': user.uid,
              'displayName': user.displayName ?? '',
              'email': user.email ?? '',
              'photoUrl': user.photoURL ?? '',
              'points': 0,
              'completedWorkouts': 0,
            };
          }
          yield _buildSnapshotFromMap(merged, user, needsRulesDeploy: true);
        }
      }
    }
  }

  Stream<List<ChallengeItem>> watchChallenges() {
    if (!_isFirebaseReady || _currentUser == null) {
      return Stream.value(defaultChallenges);
    }

    return _db
        .collection('challenges')
        .orderBy('order')
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return defaultChallenges;
      return snap.docs.map((doc) {
        final data = doc.data();
        final rawDays = data['days'] as List<dynamic>?;
        final parsedDays = (rawDays ?? const []).map((raw) {
          final m = Map<String, dynamic>.from(raw as Map);
          return ChallengeDayItem(
            dayNumber: (m['dayNumber'] as num?)?.toInt() ?? 1,
            title: (m['title'] as String?) ?? 'Day 01',
            duration: (m['duration'] as String?) ?? '28 Mints',
          );
        }).toList();

        return ChallengeItem(
          id: doc.id,
          title: (data['title'] as String?) ?? 'Squat 100 a Day',
          cardTitle: (data['cardTitle'] as String?) ?? 'Squat 100\na Day',
          description: (data['description'] as String?) ?? '',
          duration: (data['duration'] as String?) ?? '2 weeks',
          minutes: (data['minutes'] as String?) ?? '28 Mints',
          totalPointsText: (data['totalPointsText'] as String?) ?? '400 Points',
          pointsPerDay: (data['pointsPerDay'] as num?)?.toInt() ?? 40,
          imagePath: (data['imageAsset'] as String?) ??
              'assets/images/workouts/squat_challenge.jpg',
          days: parsedDays.isNotEmpty
              ? parsedDays
              : defaultChallenges.first.days,
          exercises: defaultChallengeExercises,
        );
      }).toList();
    });
  }

  /// Streams day progress map (`dayNumber.toString() -> 0.0..1.0`) for a challenge.
  Stream<Map<String, double>> watchChallengeProgress(String challengeId) {
    final user = _currentUser;
    if (user == null || challengeId.isEmpty) {
      return Stream.value(const {'1': 1.0, '2': 1.0, '3': 0.06});
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('challenge_progress')
        .doc(challengeId)
        .snapshots()
        .map((snap) {
      final data = snap.data();
      final raw = data?['dayProgress'] as Map<String, dynamic>?;
      if (raw == null) return const {};
      return raw.map(
        (k, v) => MapEntry(k, (v as num).toDouble().clamp(0.0, 1.0)),
      );
    });
  }

  Future<void> completeChallengeDay({
    required String challengeId,
    required String challengeTitle,
    required int dayNumber,
    int pointsEarned = 40,
  }) async {
    final user = _currentUser;
    if (user == null || challengeId.isEmpty) return;

    final todayKey = HomeFirestoreService.formatDateKey(DateTime.now());
    final userRef = _db.collection('users').doc(user.uid);

    try {
      final userSnap = await userRef.get();
      final userData = userSnap.data() ?? const <String, dynamic>{};
      final currentProgress =
          (userData['progressPercent'] as num?)?.toInt() ?? 45;
      final nextProgress = (currentProgress + 4).clamp(0, 100);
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
        userRef.collection('challenge_progress').doc(challengeId),
        {
          'challengeId': challengeId,
          'dayProgress': {'$dayNumber': 1.0},
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        userRef,
        {
          'uid': user.uid,
          'completedWorkouts': FieldValue.increment(1),
          'calories': FieldValue.increment(180),
          'steps': FieldValue.increment(900),
          'points': FieldValue.increment(pointsEarned),
          'progressPercent': nextProgress,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        userRef.collection('daily_stats').doc(todayKey),
        {
          'date': todayKey,
          'completedWorkouts': FieldValue.increment(1),
          'calories': FieldValue.increment(180),
          'steps': FieldValue.increment(900),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        _db.collection('leaderboard').doc(user.uid),
        {
          'uid': user.uid,
          if (displayName.isNotEmpty) 'displayName': displayName,
          'username': rawName,
          if (photoUrl.isNotEmpty) 'photoUrl': photoUrl,
          'points': FieldValue.increment(pointsEarned),
          'completedWorkouts': FieldValue.increment(1),
          'steps': FieldValue.increment(900),
          'calories': FieldValue.increment(180),
          'progressPercent': nextProgress,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      await batch.commit();

      await NotificationService.instance.addNotification(
        prefix: 'Challenge Day Completed!',
        message:
            'You earned $pointsEarned points on $challengeTitle (Day ${dayNumber.toString().padLeft(2, '0')})!',
        type: 'challenge',
      );
    } catch (_) {}
  }
}
