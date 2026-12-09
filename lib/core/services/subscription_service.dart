import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'notification_service.dart';

class SubscriptionDetails {
  final bool isActive;
  final String planName;
  final String price;
  final String startDateFormatted;
  final String endDateFormatted;
  final String paymentMethod;

  const SubscriptionDetails({
    required this.isActive,
    required this.planName,
    required this.price,
    required this.startDateFormatted,
    required this.endDateFormatted,
    required this.paymentMethod,
  });

  static const SubscriptionDetails inactive = SubscriptionDetails(
    isActive: false,
    planName: 'Free',
    price: '\$0.00',
    startDateFormatted: '-',
    endDateFormatted: '-',
    paymentMethod: 'Card',
  );

  static String formatDisplayDate(DateTime date) {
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
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${months[date.month - 1]}, ${date.year}';
  }

  factory SubscriptionDetails.fromMap(Map<String, dynamic> data) {
    final startTs = data['startDate'];
    final endTs = data['endDate'];
    final start = startTs is Timestamp ? startTs.toDate() : DateTime.now();
    final end = endTs is Timestamp
        ? endTs.toDate()
        : start.add(const Duration(days: 30));

    return SubscriptionDetails(
      isActive: (data['status'] as String?) == 'active',
      planName: (data['planName'] as String?) ?? 'Premium',
      price: (data['price'] as String?) ?? '\$14.99',
      startDateFormatted: formatDisplayDate(start),
      endDateFormatted: formatDisplayDate(end),
      paymentMethod: (data['paymentMethod'] as String?) ?? 'Card',
    );
  }
}

class InvoiceRecord {
  final String id;
  final String date;
  final String amount;
  final String planName;

  const InvoiceRecord({
    required this.id,
    required this.date,
    required this.amount,
    required this.planName,
  });

  factory InvoiceRecord.fromDoc(String id, Map<String, dynamic> data) {
    final ts = data['createdAt'];
    final dt = ts is Timestamp ? ts.toDate() : DateTime.now();
    final dateText = (data['dateText'] as String?) ??
        SubscriptionDetails.formatDisplayDate(dt);
    final price = (data['amount'] as String?) ?? '\$14.99';
    return InvoiceRecord(
      id: id,
      date: dateText,
      amount: price.startsWith('-') ? price : '-$price',
      planName: (data['planName'] as String?) ?? 'Premium',
    );
  }
}

/// Firestore backend service for user subscriptions and payment invoices:
/// - `users/{uid}/subscription/current`
/// - `users/{uid}/invoices/{invoiceId}`
class SubscriptionService {
  SubscriptionService._();

  static final SubscriptionService instance = SubscriptionService._();

  bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  User? get _currentUser =>
      _isFirebaseReady ? FirebaseAuth.instance.currentUser : null;

  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<SubscriptionDetails> watchSubscription() {
    final user = _currentUser;
    if (user == null) {
      return Stream.value(SubscriptionDetails.inactive);
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('subscription')
        .doc('current')
        .snapshots()
        .map((snap) {
      final data = snap.data();
      if (data == null) return SubscriptionDetails.inactive;
      return SubscriptionDetails.fromMap(data);
    });
  }

  Stream<List<InvoiceRecord>> watchInvoices() {
    final user = _currentUser;
    if (user == null) {
      return Stream.value(const []);
    }

    return _db
        .collection('users')
        .doc(user.uid)
        .collection('invoices')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => InvoiceRecord.fromDoc(doc.id, doc.data()))
            .toList());
  }

  Future<void> activateSubscription({
    required String planName,
    required String priceText,
    required String cardDigits,
  }) async {
    final user = _currentUser;
    if (user == null) return;

    final now = DateTime.now();
    final durationDays = switch (planName.toLowerCase()) {
      'weekly' => 7,
      'yearly' => 365,
      _ => 30,
    };
    final end = now.add(Duration(days: durationDays));
    final normalizedPlan = planName == 'Monthly' ? 'Premium' : planName;
    final last4 = cardDigits.length >= 4
        ? cardDigits.substring(cardDigits.length - 4)
        : cardDigits;
    final methodLabel = last4.isNotEmpty ? 'Card •••• $last4' : 'Card';

    final userRef = _db.collection('users').doc(user.uid);
    final batch = _db.batch();

    batch.set(
      userRef.collection('subscription').doc('current'),
      {
        'status': 'active',
        'planName': normalizedPlan,
        'price': priceText,
        'paymentMethod': methodLabel,
        'startDate': Timestamp.fromDate(now),
        'endDate': Timestamp.fromDate(end),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    batch.set(
      userRef,
      {
        'subscriptionActive': true,
        'subscriptionPlan': normalizedPlan,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    final invoiceRef = userRef.collection('invoices').doc();
    batch.set(invoiceRef, {
      'planName': normalizedPlan,
      'amount': priceText,
      'dateText': SubscriptionDetails.formatDisplayDate(now),
      'paymentMethod': methodLabel,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    try {
      await NotificationService.instance.addNotification(
        prefix: 'PureMove Pro Active!',
        message:
            'Your $normalizedPlan subscription is active. Enjoy unlimited access!',
        type: 'subscription',
      );
    } catch (_) {}
  }

  Future<void> cancelSubscription() async {
    final user = _currentUser;
    if (user == null) return;

    final userRef = _db.collection('users').doc(user.uid);
    final batch = _db.batch();

    batch.set(
      userRef.collection('subscription').doc('current'),
      {
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    batch.set(
      userRef,
      {
        'subscriptionActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();

    try {
      await NotificationService.instance.addNotification(
        prefix: 'Subscription Cancelled',
        message: 'Your PureMove Pro subscription has been cancelled.',
        type: 'subscription',
      );
    } catch (_) {}
  }
}
