import 'package:flutter/material.dart';
import '../../../core/services/notification_service.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // App theme colors
  static const Color backgroundColor = Color(0xFF111111);
  static const Color cardColor = Color(0xFF1D1D1D);
  static const Color blueColor = Color(0xFF2196F3);

  @override
  void initState() {
    super.initState();
    NotificationService.instance.ensureDefaultNotifications().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // 1. Top Header with Back Button and Title
              buildHeader(context),

              const SizedBox(height: 20),

              // 2. Notification List grouped by section from Firestore
              Expanded(
                child: StreamBuilder<List<AppNotification>>(
                  stream: NotificationService.instance.watchNotifications(),
                  builder: (context, snapshot) {
                    final notifications = snapshot.data ??
                        NotificationService.fallbackNotifications;

                    final grouped = <String, List<AppNotification>>{};
                    for (final item in notifications) {
                      grouped
                          .putIfAbsent(item.sectionTitle, () => [])
                          .add(item);
                    }

                    final entries = grouped.entries.toList();
                    return ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: entries.length,
                      itemBuilder: (context, sectionIndex) {
                        final section = entries[sectionIndex];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (sectionIndex > 0) const SizedBox(height: 14),
                            buildSectionTitle(section.key),
                            ...section.value.map(
                              (item) => GestureDetector(
                                onTap: () {
                                  if (!item.isRead) {
                                    NotificationService.instance
                                        .markAsRead(item.id);
                                  }
                                },
                                child: buildNotificationItem(
                                  prefix: item.prefix,
                                  message: item.message,
                                  time: item.formattedTime,
                                  isRead: item.isRead,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header with circular back button and title
  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: cardColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.chevron_left,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'Notification',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            fontFamily: 'Merriweather Sans',
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () {
            NotificationService.instance.markAllAsRead();
          },
          child: const Text(
            'Mark all read',
            style: TextStyle(
              color: blueColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Section Header (Recent, Yesterday, Date)
  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white60,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Single Notification Item
  Widget buildNotificationItem({
    required String prefix,
    required String message,
    required String time,
    bool isRead = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular leading avatar/placeholder
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: cardColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: isRead
                    ? Colors.white.withValues(alpha: 0.05)
                    : blueColor.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Message and Timestamp
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Highlighted blue prefix + white text
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      fontFamily: 'Merriweather Sans',
                    ),
                    children: [
                      TextSpan(
                        text: '$prefix ',
                        style: const TextStyle(
                          color: blueColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextSpan(
                        text: message,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Timestamp
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    time,
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
