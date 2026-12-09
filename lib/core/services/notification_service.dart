import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AppNotification {
  final String id;
  final String prefix;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String type;

  const AppNotification({
    required this.id,
    required this.prefix,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.type = 'general',
  });

  String get formattedTime {
    final hour24 = createdAt.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  String get sectionTitle {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(createdAt.year, createdAt.month, createdAt.day);
    final diff = today.difference(target).inDays;

    if (diff <= 0) return 'Recent';
    if (diff == 1) return 'Yesterday';

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final dayStr = createdAt.day.toString().padLeft(2, '0');
    return '$dayStr ${months[createdAt.month - 1]}, ${createdAt.year}';
  }

  factory AppNotification.fromDoc(
    String id,
    Map<String, dynamic> data,
  ) {
    final ts = data['createdAt'];
    DateTime dt;
    if (ts is Timestamp) {
      dt = ts.toDate();
    } else if (ts is String) {
      dt = DateTime.tryParse(ts) ?? DateTime.now();
    } else {
      dt = DateTime.now();
    }

    return AppNotification(
      id: id,
      prefix: (data['prefix'] as String?) ?? 'Reminder!',
      message: (data['message'] as String?) ?? '',
      createdAt: dt,
      isRead: (data['isRead'] as bool?) ?? false,
      type: (data['type'] as String?) ?? 'general',
    );
  }
}

/// Firestore backend service for user notifications (`users/{uid}/notifications`).
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  static List<AppNotification> get fallbackNotifications {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final earlier = now.subtract(const Duration(days: 4));

    return [
      AppNotification(
        id: 'default_1',
        prefix: 'Reminder!',
        message:
            "Don't forget to complete your daily workout and keep your streak alive!",
        createdAt: now,
      ),
      AppNotification(
        id: 'default_2',
        prefix: 'New Challenge Unlocked!',
        message: 'Test your skills and earn rewards today!',
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
      AppNotification(
        id: 'default_3',
        prefix: "You're Making Progress!",
        message: 'Keep up the great work and reach your next milestone!',
        createdAt: yesterday,
      ),
      AppNotification(
        id: 'default_4',
        prefix: 'Friendly Reminder!',
        message: 'Your next Challenge is waiting—keep going and have fun!',
        createdAt: earlier,
      ),
    ];
  }

  Future<void> ensureDefaultNotifications() async {
    final user = _currentUser;
    if (user == null) return;

    try {
      final col =
          _db.collection('users').doc(user.uid).collection('notifications');
      final existing = await col.limit(1).get();
      if (existing.docs.isNotEmpty) return;

      final batch = _db.batch();
      for (final item in fallbackNotifications) {
        final docRef = col.doc(item.id);
        batch.set(docRef, {
          'prefix': item.prefix,
          'message': item.message,
          'isRead': false,
          'type': item.type,
          'createdAt': Timestamp.fromDate(item.createdAt),
        });
      }
      await batch.commit();
    } catch (_) {}
  }

  Stream<List<AppNotification>> watchNotifications() {
    final user = _currentUser;
    if (user == null) {
      return Stream.value(fallbackNotifications);
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return fallbackNotifications;
      return snap.docs
          .map((doc) => AppNotification.fromDoc(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> addNotification({
    required String prefix,
    required String message,
    String type = 'general',
  }) async {
    final user = _currentUser;
    if (user == null) return;

    await _db
        .collection('users')
        .doc(user.uid)
        .collection('notifications')
        .add({
      'prefix': prefix,
      'message': message,
      'isRead': false,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> markAsRead(String notificationId) async {
    final user = _currentUser;
    if (user == null) return;

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (_) {}
  }

  Future<void> markAllAsRead() async {
    final user = _currentUser;
    if (user == null) return;

    try {
      final col =
          _db.collection('users').doc(user.uid).collection('notifications');
      final unread = await col.where('isRead', isEqualTo: false).get();
      if (unread.docs.isEmpty) return;
      final batch = _db.batch();
      for (final doc in unread.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (_) {}
  }
}
